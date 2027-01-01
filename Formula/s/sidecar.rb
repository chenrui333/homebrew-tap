class Sidecar < Formula
  desc "Terminal UI for diffs, file trees, conversation history, and tasks"
  homepage "https://github.com/marcus/sidecar"
  url "https://github.com/marcus/sidecar/archive/refs/tags/v1.18.0.tar.gz"
  sha256 "aa66fb601e3b31db9db4af900e249713cc37fe9e6e132dbe78de2637fbd04267"
  license "MIT"
  revision 1
  head "https://github.com/marcus/sidecar.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "138f9be587f5ea128d0c781a3837e7ec4a5c7886e57522feb267ac22815e4560"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "df28faabe3578ccdc3eb406793f9af8243b7d547d0d196f776e833ee00818051"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3a83f1c0f2b1478486bbb970f1e82a83b3560db6cfae2358bd2542017caab2b8"
    sha256 cellar: :any,                 arm64_linux:   "bc5b0bd9089d41cf6661c7e5c0367733eb8238c773c0e57895576436ff9b4eee"
    sha256 cellar: :any,                 x86_64_linux:  "771eea889eb36b56b0bb63886b1fbe8d5c38a38409e2f4b7c6e172af8ff7c832"
  end

  depends_on "go" => :build

  uses_from_macos "sqlite" => :test

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    ldflags = "-X main.Version=#{version}"

    system "go", "build", *std_go_args(ldflags:, output: bin/"sidecar"), "./cmd/sidecar"
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/sidecar --version")
    assert_match "Sidecar requires an interactive terminal",
                 shell_output("#{bin}/sidecar --project #{testpath} 2>&1", 1)

    # Kiro sessions are read from a SQLite database.
    project = testpath/"project"
    project.mkpath
    system "git", "init", project
    (testpath/".kiro").mkpath
    now = Time.now.to_i * 1000
    system "sqlite3", testpath/".kiro/data.sqlite3", <<~SQL
      CREATE TABLE conversations_v2 (key TEXT, conversation_id TEXT, value TEXT, created_at INTEGER, updated_at INTEGER);
      INSERT INTO conversations_v2 VALUES ('#{project.realpath}', 'HomebrewKiro', '{}', #{now}, #{now});
    SQL

    output = +""
    args = "--enable-feature=conversations_plugin --project #{project.realpath}"
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 160 rows 45; exec #{bin}/sidecar #{args}") do |r, w, pid|
      reader = Thread.new do
        loop { output << r.readpartial(4096) }
      rescue EOFError, Errno::EIO
        nil
      end
      Timeout.timeout(60) do
        # Go through the tabs until the session list shows the conversation.
        ("1".."6").cycle do |tab|
          w.write tab
          sleep 1
          break if output.include?("kiro-cli chat --resume-id HomebrewKiro")
        end
      end
    ensure
      Process.kill "KILL", pid
      Process.wait pid
      reader&.join
    end
    assert_match "HomebrewKiro", output
  end
end
