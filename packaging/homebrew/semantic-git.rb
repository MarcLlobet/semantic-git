# Template for the Homebrew tap formula (MarcLlobet/homebrew-tap/Formula/semantic-git.rb).
# The release workflow updates `url` and `sha256` in the tap automatically.
class SemanticGit < Formula
  desc "Git subcommands (git feat, git fix, ...) that write consistent commit messages"
  homepage "https://github.com/MarcLlobet/semantic-git"
  url "https://github.com/MarcLlobet/semantic-git/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "0000000000000000000000000000000000000000000000000000000000000000"
  license "MIT"

  def install
    libexec.install "bin", "lib"
    Dir[libexec/"bin/git-*"].each { |f| bin.install_symlink f => File.basename(f) }
  end

  test do
    system "git", "init"
    assert_match "feat: add feat", shell_output("#{bin}/git-feat --dry-run")
    assert_match "semantic-git #{version}", shell_output("#{bin}/git-feat --version")
  end
end
