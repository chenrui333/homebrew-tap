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
    manifest_sha256 "11d122193d4cd8a2bd080c86e4e17ac4a99ad72e02ebeefd2fc882d4f6d9a8a9"
    sha256 cellar: :any, arm64_tahoe:   "03b5f2f2a0b1761c5d4e27866d62bfbe3ec3cb2fc80b8ee99522f01bf4e3c065"
    sha256 cellar: :any, arm64_sequoia: "abb486f76d5eee4037f643a77934b35a474e6202b8e39e3bc4508bf61deed00f"
    sha256 cellar: :any, arm64_linux:   "fed1d0f824db3d41a325d252a0125f7a4031ad01cb06312038e89c0d98a80c0f"
    sha256 cellar: :any, x86_64_linux:  "876d0ce9ed43e67ab3afec91d9d61c483523c355e73fbb0c8d6536b2f2afbd0f"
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
