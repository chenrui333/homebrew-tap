class Icm < Formula
  desc "Persistent memory with hybrid search for AI agents"
  homepage "https://github.com/rtk-ai/icm"
  url "https://github.com/rtk-ai/icm/archive/refs/tags/icm-v0.11.7.tar.gz"
  sha256 "30d5d20708d3cfb7fdd9d111069483158de50a19bef8037a956fd9f1e8ec342d"
  license "Apache-2.0"
  head "https://github.com/rtk-ai/icm.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "368be430dbf658f575c98a7da5d0fde0efb6eee463cbba5e61a84409558278fd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "3c3754aa93ed68e7188d289f916f6c7386173249f8cc48badbcb7c8450aeb6a8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "450821cdc9b3162b09de21c7773c63681559478e7fec0c76f041cabd4afb8400"
    sha256 cellar: :any,                 arm64_linux:   "7e6e31e025c9820ae4c9e872d108c5b1c084044839b9a00c5a382f989c0dded1"
    sha256 cellar: :any,                 x86_64_linux:  "376343c62d9b8e73b35b3a4dd1d2030e3257ca61e7e1f89a189e00562a017fc7"
  end

  depends_on "bun" => :build
  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "onnxruntime"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
    cd "crates/icm-cli/web" do
      system formula_opt_bin("bun")/"bun", "install", "--frozen-lockfile"
    end
  end

  def install
    cd "crates/icm-cli/web" do
      system formula_opt_bin("bun")/"bun", "run", "--bun", "build"
    end

    # Use Homebrew's ONNX Runtime instead of downloading a prebuilt library.
    # Retain every default storage backend, TUI, HTTP API, and the built web UI.
    features = %w[embeddings-dynamic tui http-api backend-sqlite postgres opensearch web]
    system "cargo", "install", *std_cargo_args(path: "crates/icm-cli"),
           "--no-default-features", "--features", features.join(",")
    libexec.install bin/"icm"
    ort_library = formula_opt_lib("onnxruntime")/shared_library("libonnxruntime")
    (bin/"icm").write_env_script libexec/"icm", ORT_DYLIB_PATH: "${ORT_DYLIB_PATH:-#{ort_library}}"
  end

  service do
    run [opt_bin/"icm", "serve", "--http", "127.0.0.1:3000"]
    keep_alive true
    log_path var/"log/icm.log"
    error_log_path var/"log/icm.log"
  end

  test do
    require "json"

    assert_match version.to_s, shell_output("#{bin}/icm --version")
    database = testpath/"memories.db"
    system bin/"icm", "--db", database, "--no-embeddings", "store",
           "--topic", "homebrew", "--content", "Homebrew xenolith fixture memory"
    result = JSON.parse(shell_output("#{bin}/icm --db #{database} --no-embeddings recall xenolith --format json"))
    assert_equal 1, result.length
    assert_match "Homebrew xenolith fixture memory", result.first.to_json
    assert_path_exists database
  end
end
