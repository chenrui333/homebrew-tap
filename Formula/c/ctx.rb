class Ctx < Formula
  desc "Search the coding agent history already on your machine"
  homepage "https://github.com/ctxrs/ctx"
  url "https://github.com/ctxrs/ctx/archive/refs/tags/v2.7.1.tar.gz"
  sha256 "e09f0cbe258691f37db7bde900f6eccba340b89df6f49e276e36ef96d7565cd1"
  license "Apache-2.0"
  head "https://github.com/ctxrs/ctx.git", branch: "main"

  # Upstream also has tags such as `backup/public-main-before-cli-reset-20260626-150944-CDT`.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a824eadbe0ccf96838970be908a12b6b032ce93a3d90f770e5c4bb574a5167be"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e1245625354adf25b01863c52dc39065ffe097a007e2c19c7142fc428a3c3066"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "933a5306cdcd0585ffc4283643da97f97791fe0e87f48b85a244417b2c2051c0"
    sha256 cellar: :any,                 arm64_linux:   "1bff53915b634443e2adfd388bf044ac3c0e122bd864280d278ecdf573cb72bf"
    sha256 cellar: :any,                 x86_64_linux:  "a27c6a8a907ad7c602854c3ae50de7dba71c777b01b705a953835ba51e6f757c"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "onnxruntime" => :no_linkage
  depends_on "xz"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # The daemon is part of ctx itself, not a separately installed helper.
    system "cargo", "install", *std_cargo_args(path: "crates/ctx-cli", root: libexec)
    # Keep semantic search available using the packaged native library rather
    # than requiring an upstream compiled ONNX Runtime sidecar.
    (bin/"ctx").write <<~SH
      #!/bin/sh
      export CTX_ONNXRUNTIME_DIR="${CTX_ONNXRUNTIME_DIR:-#{formula_opt_lib("onnxruntime")}}"
      exec "#{libexec}/bin/ctx" "$@"
    SH
    chmod 0755, bin/"ctx"
    (pkgshare/"skills").install "skills/ctx"
  end

  service do
    run [opt_bin/"ctx", "daemon", "run"]
    keep_alive true
    log_path var/"log/ctx.log"
    error_log_path var/"log/ctx.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ctx --version")

    (testpath/"history").mkpath
    ENV["CTX_DATA_ROOT"] = (testpath/"history").to_s
    status = JSON.parse(shell_output("#{bin}/ctx status --format=json"))
    assert_equal false, status.fetch("initialized")
  end
end
