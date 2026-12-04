require "open3"

module RarparReleaseSelection
  MIN_GLIBC_VERSION = [2, 35].freeze

  def self.glibc_supported?
    version = glibc_version
    return false unless version

    (version <=> MIN_GLIBC_VERSION) >= 0
  end

  def self.glibc_version
    output = capture_getconf || capture_ldd
    match = output.to_s.match(/(?:glibc|GNU libc|GLIBC)[^0-9]*(\d+)\.(\d+)/i)
    return unless match

    [match[1].to_i, match[2].to_i]
  end

  def self.capture_getconf
    output, status = Open3.capture2("getconf", "GNU_LIBC_VERSION")
    status.success? ? output.strip : nil
  rescue
    nil
  end

  def self.capture_ldd
    output, status = Open3.capture2e("ldd", "--version")
    status.success? ? output.lines.first.to_s.strip : nil
  rescue
    nil
  end
end

class Rarpar < Formula
  desc "Smart RAR/PAR2 repair and extraction CLI"
  homepage "https://github.com/scryer-media/rarpar"
  version "0.11.0"
  license all_of: ["GPL-3.0-or-later", :cannot_represent]

  on_macos do
    on_arm do
      url "https://github.com/scryer-media/rarpar/releases/download/rarpar-v0.11.0/rarpar-rarpar-v0.11.0-darwin-arm64.tar.gz"
      sha256 "f02c17f3cbcc10f83bc884ff95fa513121828c838f2db0674b2c7eec32b1106a"
    end

    on_intel do
      url "https://github.com/scryer-media/rarpar/releases/download/rarpar-v0.11.0/rarpar-rarpar-v0.11.0-darwin-x86_64.tar.gz"
      sha256 "c957d045b6a481bde2adced71eb3ba3e0fbc48a7ec45b859ce30a8076308faa8"
    end
  end

  on_linux do
    on_arm do
      if RarparReleaseSelection.glibc_supported?
        url "https://github.com/scryer-media/rarpar/releases/download/rarpar-v0.11.0/rarpar-rarpar-v0.11.0-linux-arm64-gnu-direct.tar.gz"
        sha256 "a905b3551bfa64cf8e71f5ccb0a0d1cbb5eb2a82e5fbde0bd720e5178c887aa0"
      else
        url "https://github.com/scryer-media/rarpar/releases/download/rarpar-v0.11.0/rarpar-rarpar-v0.11.0-linux-arm64-musl-direct.tar.gz"
        sha256 "fe06694654e6061694418dc28d6bf7e10e3f9ea047b36d939e524062b37ac2b8"
      end
    end

    on_intel do
      if RarparReleaseSelection.glibc_supported?
        url "https://github.com/scryer-media/rarpar/releases/download/rarpar-v0.11.0/rarpar-rarpar-v0.11.0-linux-x86_64-gnu-direct.tar.gz"
        sha256 "8bebaace8c3f82b49c47b3cb5c7693ee8544e5b48b9e0ca0faf0fcfc50ef25d4"
      else
        url "https://github.com/scryer-media/rarpar/releases/download/rarpar-v0.11.0/rarpar-rarpar-v0.11.0-linux-x86_64-musl-direct.tar.gz"
        sha256 "adca0d29ffe72bc806137056ef7c36d5ddca05d09cc1b4b44439a9a0620207dc"
      end
    end
  end

  def install
    bin.install "rarpar"
    man1.install "share/man/man1/rarpar.1" if File.exist?("share/man/man1/rarpar.1")
    bash_completion.install "share/bash-completion/completions/rarpar" if File.exist?("share/bash-completion/completions/rarpar")
    if File.exist?("share/zsh/site-functions/_rarpar")
      zsh_completion.install "share/zsh/site-functions/_rarpar"
    end
    if File.exist?("share/fish/vendor_completions.d/rarpar.fish")
      fish_completion.install "share/fish/vendor_completions.d/rarpar.fish"
    end
    pkgshare.install "README.md" if File.exist?("README.md")
    pkgshare.install "LICENSE" if File.exist?("LICENSE")
  end

  test do
    assert_match "rarpar", shell_output("#{bin}/rarpar --help")
    assert_match "rarpar #{version}", shell_output("#{bin}/rarpar --version")
    assert_path_exists man1/"rarpar.1"
  end
end
