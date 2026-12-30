class Gitwig < Formula
  desc "Terminal interface for Git"
  homepage "https://github.com/tareqmy/gitwig"
  url "https://github.com/tareqmy/gitwig/archive/refs/tags/v2.8.3.tar.gz"
  sha256 "15a03cc01f528bd2e915c170e1a1c0a7c2800fa5efbbe41769c3eba50cbbd163"
  license "MIT"
  revision 1
  head "https://github.com/tareqmy/gitwig.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "35caefc6580cb832b470e8c5978cdd84fe04cd911e1989677c35a2fff34cb644"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "aa0e2914110b6a86f4fc98975b9b51538af1abef7a0751f5b05cc962f99dda39"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2ca967b7873066da01efaa44e18568d38d633cdb7fa261eee91443f5ed3b03ce"
    sha256 cellar: :any,                 arm64_linux:   "e5ea9f2fc3c26f2fece2996158c039a593e9289a8504717d6e74f28554f92863"
    sha256 cellar: :any,                 x86_64_linux:  "cf6f8e5f745c492939abc8830f1bdb9c2b738b6ff06799ea87246664b8280598"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2@1.9" # libgit2-sys 0.18 needs libgit2 1.9

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"

    system "cargo", "install", *std_cargo_args
  end

  test do
    require "pty"
    require "timeout"
    require "utils/linkage"

    assert_match version.to_s, shell_output("#{bin}/gitwig --version")
    assert_match version.to_s, shell_output("#{bin}/gtg --version")
    with_env(PATH: testpath.to_s) do
      output = shell_output("#{bin}/gitwig 2>&1", 1)
      assert_match "'git' command-line tool not found on PATH", output
    end

    # The repository list shows the branch after libgit2 has opened the repository.
    system "git", "init", "--quiet", "--initial-branch=cellarkeg", "repo"
    system "git", "-C", "repo", "commit", "--quiet", "--allow-empty", "--message", "hops"
    (testpath/"config.toml").write "items = [\"#{testpath}/repo\"]\n"
    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 160 rows 40; exec #{bin}/gitwig config.toml") do |r, w, pid|
      Timeout.timeout(30) do
        output << r.readpartial(4096) until output.include?("cellarkeg")
      end
    rescue EOFError, Errno::EIO
      nil
    ensure
      begin
        Process.kill("KILL", pid)
      rescue Errno::ESRCH
        nil
      end
      # Unread output blocks reaping on macOS until both ends are closed.
      r.close
      w.close
      Process.wait(pid)
    end
    assert_match "cellarkeg", output

    library = formula_opt_lib("libgit2@1.9")/shared_library("libgit2")
    assert Utils.binary_linked_to_library?(bin/"gitwig", library),
           "No linkage with libgit2! Cargo is likely using a vendored version."
  end
end
