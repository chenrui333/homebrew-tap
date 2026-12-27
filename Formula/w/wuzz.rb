class Wuzz < Formula
  desc "Interactive command-line tool for HTTP inspection"
  homepage "https://github.com/asciimoo/wuzz"
  license "AGPL-3.0-only"
  head "https://github.com/asciimoo/wuzz.git", branch: "master"

  stable do
    url "https://github.com/asciimoo/wuzz/archive/refs/tags/v0.5.0.tar.gz"
    sha256 "721ea7343698e9f3c69e09eab86b9b1fef828057655f7cebc1de728c2f75151e"

    # Add the go.sum file missing from the release.
    patch do
      url "https://github.com/asciimoo/wuzz/commit/935e455b3b52dd50a947f29d62b72f38ad7f83a2.patch?full_index=1"
      sha256 "d19cbf2d8591cd77fd5af45ce1dfdf04d6e0a30467ef908965cf88aafca8d0cb"
      type :backport
      resolves "https://github.com/asciimoo/wuzz/pull/156"
    end

    # Replace the terminal library that does not support Apple silicon.
    patch do
      url "https://github.com/asciimoo/wuzz/commit/d11f51700313f9ec5f5b8ab285c7ac7f9215b38f.patch?full_index=1"
      sha256 "c59d754b561873a0c0a60c6e59521203faa5ae529baa00d2d53605ce2d95237b"
      type :backport
      resolves "https://github.com/asciimoo/wuzz/pull/158"
    end

    # Update golang.org/x/sys to a version that builds with current Go on macOS.
    patch do
      url "https://github.com/asciimoo/wuzz/commit/e655a36103f77d2a4a0e9d3b25f5b2ebc5759385.patch?full_index=1"
      sha256 "df35a93a8e962f64e30484ab6fc8d7b96ad8b2bd92d35715b5eb2ff1b3ce5034"
      type :backport
    end
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b1a65b1b7422a7cc2a61f4b07c6cd86e3d5603cf1d2174c65c5d28c12af3eed6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "2ac71ce8d0ccc58967ac41abae747ed02a23dc3e402b50abe41453a06a427a43"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2ac71ce8d0ccc58967ac41abae747ed02a23dc3e402b50abe41453a06a427a43"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "bb16014723a77571a33f40f3c21ab23af6d94d5b98ae98d55b88411e79f1b25e"
    sha256 cellar: :any,                 x86_64_linux:  "1167b7bcf5207496daf5382aaaeb15cd3dbb999c77c6b86e79ea77bb0ff6c20f"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/wuzz --version")

    # The argument error is reported only after the terminal UI has started.
    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/wuzz --header") do |reader, writer, pid|
      Timeout.timeout(30) { loop { output << reader.readpartial(4096) } }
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
    assert_match "Error! No header value specified", output
    refute_match "panic", output
  end
end
