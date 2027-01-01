class Trex < Formula
  desc "Terminal app for writing, visualizing, and testing regular expressions"
  homepage "https://github.com/samyakbardiya/trex"
  url "https://github.com/samyakbardiya/trex/archive/refs/tags/v0.0.1.tar.gz"
  sha256 "61fec158ef869917c1758b5e35e1ca513139df64cedcd33c0db1eb286ec66e42"
  license "MIT"
  revision 1
  head "https://github.com/samyakbardiya/trex.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f93b8bfe586d9d3956f11ac3863f1b5d41b86f0af4d29d66fe91688245d0dc98"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "747ee605e5a5b9ecfd46d115623e6ce7c59b9358fe47bb9a17677c3085fd825c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "329a033c0be1c20b95f6888999a6b48ade61a6181b3b6f9ca73e3950dd67bcc6"
    sha256 cellar: :any,                 arm64_linux:   "0475ff1d3c1320cc44d6047320c0ee879e7672ce3d94d92c33b634185e99b123"
    sha256 cellar: :any,                 x86_64_linux:  "3dee55706ae424464ec866a85bfee3a9992aae7d94a447aa819e8652d04cc254"
  end

  depends_on "go" => :build

  on_linux do
    depends_on "libx11"
  end

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    ldflags = "-X github.com/samyakbardiya/trex/cmd.version=v#{version}"
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match "trex version v#{version}", shell_output("#{bin}/trex --version")

    fixtures = testpath/"fixtures"
    fixtures.mkpath

    output = shell_output("#{bin}/trex #{fixtures} 2>&1", 1)
    assert_match "path is a directory, not a file:", output
    assert_match fixtures.to_s, output

    return unless OS.linux?

    require "pty"
    require "timeout"

    # Copying without a display must not crash.
    ENV.delete "DISPLAY"
    (testpath/"sample.txt").write "abc 123"
    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/trex sample.txt") do |r, w, pid|
      Timeout.timeout(30) do
        output << r.readpartial(4096) until output.include?("abc")
        w.write "[0-9]+\r\u0003"
        loop { output << r.readpartial(4096) }
      end
    rescue EOFError, Errno::EIO
      Process.wait pid
      assert_predicate $CHILD_STATUS, :success?
    ensure
      begin
        Process.kill "KILL", pid
      rescue Errno::ESRCH
        nil
      end
    end
    refute_match "CGO_ENABLED=0", output
  end
end
