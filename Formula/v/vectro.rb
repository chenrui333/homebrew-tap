class Vectro < Formula
  desc "RPN calculator for the terminal"
  homepage "https://github.com/gurgeous/vectro"
  url "https://github.com/gurgeous/vectro/archive/refs/tags/0.1.0.tar.gz"
  sha256 "9ac62779ebb7154a39dfb5ab7aaf58430ee247cf4d512f5bd0a8f8ede018cccb"
  license "MIT"
  head "https://github.com/gurgeous/vectro.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "11b47957f732b1b52bc34835c3c01a9a56e85366246712fdaddf00ade9999892"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "2d057d7a3c740936fcece412de7fe994b8e8164fb19ece25a12d7efcf2f10645"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2d057d7a3c740936fcece412de7fe994b8e8164fb19ece25a12d7efcf2f10645"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "9b1c789264659af8c082d832caa720bee12e3803a97231062deae6a683d77fcf"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "2309aab6fb9fd04b2a0a68211331d17fb140eed91487e7f374b87bcff7352f23"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser), "./cmd"
  end

  test do
    require "pty"
    require "timeout"
    require "yaml"

    assert_match version.to_s, shell_output("#{bin}/vectro --version")

    state = testpath/"config/vectro/state.yml"
    state.write <<~YAML
      version: 1
      stack: ["2", "3"]
      history: []
    YAML
    output = +""
    PTY.spawn({ "TERM" => "screen-256color", "XDG_CONFIG_HOME" => "#{testpath}/config" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/vectro") do |reader, writer, pid|
      Timeout.timeout(30) do
        output << reader.readpartial(4096) until output.include?("history")
        writer.write "+"
        output << reader.readpartial(4096) until output.include?("2 + 3 = 5")
        # Quitting saves the stack and history.
        writer.write "q"
        loop { output << reader.readpartial(4096) }
      end
    rescue EOFError, Errno::EIO
      nil
    ensure
      begin
        Process.kill("KILL", pid)
      rescue Errno::ESRCH
        nil
      end
      reader.close
      writer.close
      Process.wait(pid)
    end
    saved = YAML.safe_load(state.read)
    assert_equal ["5"], saved["stack"]
    assert_equal ["2 + 3 = 5"], saved["history"]
  end
end
