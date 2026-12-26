class Termpicker < Formula
  desc "Color picker for the terminal"
  homepage "https://github.com/ChausseBenjamin/termpicker"
  url "https://github.com/ChausseBenjamin/termpicker/archive/refs/tags/v1.5.3.tar.gz"
  sha256 "976b87b7682c86b9fddfe5295671f032d86b3e377a8b2ceccc18bef6bde90b1b"
  license "Beerware"
  head "https://github.com/ChausseBenjamin/termpicker.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "877224df711ea2262bd6a9c5dbb3a8dd05a1ccfa4739761ccf4a52b9908a5311"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b9bacbc88b6b18a60bd58c240953d10a26398cd521ed45cd0cb2e8a4595fc411"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b9bacbc88b6b18a60bd58c240953d10a26398cd521ed45cd0cb2e8a4595fc411"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "8e9710b6a5ba10597a70031ab597a0750d3886627fe1f0a06bb529d211729235"
    sha256 cellar: :any,                 x86_64_linux:  "b44d8a437bec5755213f42722f47d525d534812cf1eaabd9ae0b82b745d60902"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")

    cd "internal/documentation" do
      system "go", "run", "."
      man1.install "termpicker.1"
    end
    # The fish script completes a command named `completion` instead of `termpicker`.
    generate_completions_from_executable(bin/"termpicker", "completion", shells: [:bash, :zsh])
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/termpicker --version")
    assert_match "Failed to parse preview Color",
                 shell_output("#{bin}/termpicker --foreground-sample invalid", 1)

    # In oneshot mode `r` prints the current color as RGB and exits.
    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/termpicker --oneshot --color '#b7416e'") do |r, w, pid|
      Timeout.timeout(20) do
        loop do
          output << r.readpartial(4096)
          next unless output.include?("\e[?1049h")

          w.write "r"
          break
        end

        loop { output << r.readpartial(4096) }
      rescue EOFError, Errno::EIO
        nil
      ensure
        begin
          Process.kill("KILL", pid)
        rescue Errno::ESRCH
          nil
        end
        # macOS cannot reap a child with unread PTY output, so close both ends first.
        r.close
        w.close
        Process.wait(pid)
      end
    end
    assert_match "rgb(183, 65, 110)", output
  end
end
