class HindsightControlPlane < Formula
  desc "Web control plane for the Hindsight agent memory server"
  homepage "https://hindsight.vectorize.io"
  url "https://github.com/hindsightai/hindsight/archive/refs/tags/v1.4.1.tar.gz"
  sha256 "cd5d7e9e1102a880d67be73cd68cf08ef5559cda8c6c1365ddb80c8d16846ab6"
  license all_of: ["MIT", "OFL-1.1"]
  head "https://github.com/hindsightai/hindsight.git", branch: "main"

  # Upstream also tags its integrations, for example `integrations/n8n/v0.1.4`.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    sha256 cellar: :any, arm64_tahoe:   "c52dddd2ea224efec44275ccc23c38573ae545c94aeb4f3189d4f7b98acf1ebf"
    sha256 cellar: :any, arm64_sequoia: "787d2a89b7e8ff105d80d9d9c07bf76b2489cabc77c89bee50b7bc5ba5ee8ef2"
    sha256 cellar: :any, arm64_linux:   "e02ecb48cd5244fba04288612ba4ebb3c42bc27c17c2769215deb0bfde6c2ce0"
    sha256 cellar: :any, x86_64_linux:  "b66a0484516df21300f98be0fb47f5fa1093197a7edb598085bba85b6c2d5e96"
  end

  depends_on "node"

  # Build tools acquire source dependencies; the test serves a loopback fixture.
  allow_network_access! [:build, :test]

  def install
    ENV["NEXT_TELEMETRY_DISABLED"] = "1"
    (pkgshare/"fonts").install "hindsight-control-plane/src/app/fonts/LICENSE.md"
    system "npm", "ci", "--ignore-scripts"
    system "npm", "run", "build", "--workspace=@vectorize-io/hindsight-control-plane"
    cd "hindsight-control-plane" do
      inreplace "bin/cli.js", "spawn('node',", "spawn('#{formula_opt_bin("node")}/node',"
      libexec.install "bin", "standalone"
    end
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    native = %W[sharp-#{os}-#{arch} sharp-libvips-#{os}-#{arch}]
    libexec.glob("standalone/node_modules/@img/sharp-*").each do |dir|
      rm_r(dir) unless native.include?(dir.basename.to_s)
    end
    (bin/"hindsight-control-plane").write <<~SH
      #!/bin/bash
      exec "#{formula_opt_bin("node")}/node" "#{libexec}/bin/cli.js" "$@"
    SH
    chmod 0755, bin/"hindsight-control-plane"
  end

  def caveats
    <<~EOS
      This is the control-plane UI, not the Hindsight Python API server.
      Configure the separate API with --api-url or HINDSIGHT_CP_DATAPLANE_API_URL.
    EOS
  end

  service do
    run [opt_bin/"hindsight-control-plane", "--hostname", "127.0.0.1"]
    log_path var/"log/hindsight-control-plane.log"
    error_log_path var/"log/hindsight-control-plane.log"
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    port = free_port
    pid = spawn bin/"hindsight-control-plane", "--hostname", "127.0.0.1", "--port", port.to_s,
                "--api-url", "http://127.0.0.1:1",
                out: (testpath/"server.log").to_s, err: (testpath/"server.log").to_s
    begin
      sleep 1
      html = shell_output("curl --location --silent --show-error --retry 20 --retry-connrefused --retry-delay 1 " \
                          "http://localhost:#{port}/")
      assert_match "Hindsight", html
      assets = html.scan(%r{/_next/static/[^"\s]+\.css}).uniq
      refute_empty assets
      css = assets.map do |asset|
        shell_output("curl --fail --silent --show-error http://localhost:#{port}#{asset}")
      end.join("\n")
      assert_match "@font-face", css
    ensure
      Process.kill "TERM", pid
      Process.wait pid
    end
  end
end
