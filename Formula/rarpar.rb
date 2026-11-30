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
  version "0.10.0"
  license all_of: ["GPL-3.0-or-later", :cannot_represent]

  on_macos do
    on_arm do
      url "https://github.com/scryer-media/rarpar/releases/download/rarpar-v0.10.0/rarpar-rarpar-v0.10.0-darwin-arm64.tar.gz"
      sha256 "9aa552d51f5f2ed0f3b0a36d2436d027ad887214e14a3777c30a5843ab868022"
    end

    on_intel do
      url "https://github.com/scryer-media/rarpar/releases/download/rarpar-v0.10.0/rarpar-rarpar-v0.10.0-darwin-x86_64.tar.gz"
      sha256 "21c4065a6f13eea2da9075f4aa945c70b9df2829ae46668ff4dd3eb5db5db9f7"
    end
  end

  on_linux do
    on_arm do
      if RarparReleaseSelection.glibc_supported?
        url "https://github.com/scryer-media/rarpar/releases/download/rarpar-v0.10.0/rarpar-rarpar-v0.10.0-linux-arm64-gnu-direct.tar.gz"
        sha256 "f2782e1b80d2000966d447f8704e58573389cf5528bcb1cbbfd24e8aaa99c14d"
      else
        url "https://github.com/scryer-media/rarpar/releases/download/rarpar-v0.10.0/rarpar-rarpar-v0.10.0-linux-arm64-musl-direct.tar.gz"
        sha256 "034125f8c8034d746ed3ba94edd3ea49d18036c1a86b620bed3ccfd2c993bd31"
      end
    end

    on_intel do
      if RarparReleaseSelection.glibc_supported?
        url "https://github.com/scryer-media/rarpar/releases/download/rarpar-v0.10.0/rarpar-rarpar-v0.10.0-linux-x86_64-gnu-direct.tar.gz"
        sha256 "2e5863584fa7037059001f655c7041efecf860018aee81f98d689810bef71ec7"
      else
        url "https://github.com/scryer-media/rarpar/releases/download/rarpar-v0.10.0/rarpar-rarpar-v0.10.0-linux-x86_64-musl-direct.tar.gz"
        sha256 "d3eb3dfbd6a25b2fc20aa39607ea6fb13faba624ba0ca88b992881764912e919"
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
