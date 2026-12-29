class Icm < Formula
  desc "Persistent memory with hybrid search for AI agents"
  homepage "https://github.com/rtk-ai/icm"
  url "https://github.com/rtk-ai/icm/archive/refs/tags/icm-v0.11.13.tar.gz"
  sha256 "9f858478c01daabaf1abd66e30869e509d6d15768a55e9bd0e461c8248511b97"
  license "Apache-2.0"
  head "https://github.com/rtk-ai/icm.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ec08bc7945d724d095a84501c23bd0c2a93216cbd37af49f71795632d9148048"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4eb44493657c45004b5543fb47d15b7bf8c011b911d14be7b776ce8406702b88"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "761d98af99722097e32513bd62bb505d74c6c8c03915803e19cdd4e8653859df"
    sha256 cellar: :any,                 arm64_linux:   "312761ac2260a876b96966c9863b48d02fbf6576f143f6a4ae4bd60ae5f9efc2"
    sha256 cellar: :any,                 x86_64_linux:  "3d4fc160c527c75db0e45bd9243f27b38d965f5aa9c61ae1271a2491b6fd4804"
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
