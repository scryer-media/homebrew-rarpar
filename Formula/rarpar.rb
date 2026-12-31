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
  version "0.11.4"
  license all_of: ["GPL-3.0-or-later", :cannot_represent]

  on_macos do
    on_arm do
      url "https://github.com/scryer-media/rarpar/releases/download/rarpar-v0.11.4/rarpar-rarpar-v0.11.4-darwin-arm64.tar.gz"
      sha256 "f7f00ddbd92fd99b15f7d447044a188c75ed07d829a33da999ab48e80d9da563"
    end

    on_intel do
      url "https://github.com/scryer-media/rarpar/releases/download/rarpar-v0.11.4/rarpar-rarpar-v0.11.4-darwin-x86_64.tar.gz"
      sha256 "2a7e02c1b3eb302fd50da1f205080fa0626c2408beab00e5478d4f00f01f33fa"
    end
  end

  on_linux do
    on_arm do
      if RarparReleaseSelection.glibc_supported?
        url "https://github.com/scryer-media/rarpar/releases/download/rarpar-v0.11.4/rarpar-rarpar-v0.11.4-linux-arm64-gnu-direct.tar.gz"
        sha256 "9b1abf5aa398b7ff2cb37f65220206efcb2de239e503e4bdb092066526ff2923"
      else
        url "https://github.com/scryer-media/rarpar/releases/download/rarpar-v0.11.4/rarpar-rarpar-v0.11.4-linux-arm64-musl-direct.tar.gz"
        sha256 "e9eb2cd643d4733eda517d79b836871ca305801e86d0aff115ecd9322af520ef"
      end
    end

    on_intel do
      if RarparReleaseSelection.glibc_supported?
        url "https://github.com/scryer-media/rarpar/releases/download/rarpar-v0.11.4/rarpar-rarpar-v0.11.4-linux-x86_64-gnu-direct.tar.gz"
        sha256 "ab91a59f741aaf93c330ddd4906b639c84bfe74f49e212cb3327604cf584547b"
      else
        url "https://github.com/scryer-media/rarpar/releases/download/rarpar-v0.11.4/rarpar-rarpar-v0.11.4-linux-x86_64-musl-direct.tar.gz"
        sha256 "99bbc3a063ba431ed41f039e80209acebfe8ddc37cfb8a0f96a215b3f5bffae5"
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
