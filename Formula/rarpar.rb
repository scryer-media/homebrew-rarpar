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
  version "0.11.1"
  license all_of: ["GPL-3.0-or-later", :cannot_represent]

  on_macos do
    on_arm do
      url "https://github.com/scryer-media/rarpar/releases/download/rarpar-v0.11.1/rarpar-rarpar-v0.11.1-darwin-arm64.tar.gz"
      sha256 "5c3846efc4d8a3d0139710bd95cb072e27cddafe2d81dc936a4fdb4f84d37708"
    end

    on_intel do
      url "https://github.com/scryer-media/rarpar/releases/download/rarpar-v0.11.1/rarpar-rarpar-v0.11.1-darwin-x86_64.tar.gz"
      sha256 "e601bd09a75fa01524e6c39db9be678fa768cfdebecb5a1c569a31abfbf3c604"
    end
  end

  on_linux do
    on_arm do
      if RarparReleaseSelection.glibc_supported?
        url "https://github.com/scryer-media/rarpar/releases/download/rarpar-v0.11.1/rarpar-rarpar-v0.11.1-linux-arm64-gnu-direct.tar.gz"
        sha256 "3a1bc610fd48b9d9a20c9aafe6f3be6190b04a4894ac186b82202a060698582f"
      else
        url "https://github.com/scryer-media/rarpar/releases/download/rarpar-v0.11.1/rarpar-rarpar-v0.11.1-linux-arm64-musl-direct.tar.gz"
        sha256 "a63a57bba843a2d0dee6f6fc57f8cf126a882fd82d7ee6f62ef59cf780759c1b"
      end
    end

    on_intel do
      if RarparReleaseSelection.glibc_supported?
        url "https://github.com/scryer-media/rarpar/releases/download/rarpar-v0.11.1/rarpar-rarpar-v0.11.1-linux-x86_64-gnu-direct.tar.gz"
        sha256 "74ad4b33e182b47ee007db5fef24f4da450cc1d4eb2b48281e3357dfb7633e70"
      else
        url "https://github.com/scryer-media/rarpar/releases/download/rarpar-v0.11.1/rarpar-rarpar-v0.11.1-linux-x86_64-musl-direct.tar.gz"
        sha256 "490302bcadae73bd7482029e42bf6aa5daf8e3dabf771d8bdd1a1823d8fda6e5"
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
