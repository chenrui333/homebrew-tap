class Agentty < Formula
  desc "Terminal AI pair programmer written in modern C++"
  homepage "https://github.com/xibe-ai/xibe"
  # Upstream renamed agentty to xibe; the old repository no longer contains the source.
  url "https://github.com/xibe-ai/xibe.git",
      tag:      "v0.9.90",
      revision: "1f829064122aede2542bed00395bdb59eb667f2e"
  # Apache-2.0: acp-cpp, jsonrpc-cpp and mcp-cpp; Unicode-DFS-2016: the ICU headers in tree-sitter.
  license all_of: ["MIT", "Apache-2.0", "Unicode-DFS-2016"]
  head "https://github.com/xibe-ai/xibe.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a320dc2e42db1fb6d833451bef3c45515574d54794e85f1ff23bdb8731564eb6"
    sha256               arm64_tahoe:   "7bd9e4c11cabeff3b10fb9efcdb5a2ae4dfdeb68036222091cbd36535a3aa6f4"
    sha256               arm64_sequoia: "cb00da55c02ac8b68db2f060b10e615eb06f3d11b38e545b48e45465e7944b3d"
    sha256 cellar: :any, arm64_linux:   "31aa420bce0b09094d7f323592ef7969b98182a42799e03fdffc34e9e6ee67a1"
    sha256 cellar: :any, x86_64_linux:  "b8349689f79be5ac10d69de3c83677e45ed692123b601a9909c1735724734c21"
  end

  depends_on "cmake" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "libnghttp2"
  depends_on "nlohmann-json"
  depends_on "openssl@4"
  depends_on "simdjson"

  on_macos do
    depends_on "llvm"
  end

  on_linux do
    depends_on "gcc"

    fails_with :gcc do
      version "15"
      cause "jaal's C++26 structured binding packs (P1061) require GCC 16 or newer."
    end
  end

  deny_network_access!

  def install
    # Homebrew's dependency provider runs before FetchContent's system-package fallback.
    inreplace "cmake/XibeSubmodules.cmake",
              "FetchContent_MakeAvailable(nlohmann_json simdjson)", <<~CMAKE
                find_package(nlohmann_json CONFIG REQUIRED)
                find_package(simdjson CONFIG REQUIRED)
    CMAKE
    inreplace "third_party/mcp-cpp/CMakeLists.txt", "FetchContent_MakeAvailable(nlohmann_json)",
              "find_package(nlohmann_json CONFIG REQUIRED)"
    if OS.mac?
      # The linked brewed libc++ supplies facilities absent from older macOS runtimes.
      ENV.llvm_clang
      llvm = Formula["llvm"]
      ENV.append "CXXFLAGS", "-nostdinc++ -isystem #{llvm.opt_include}/c++/v1"
      ENV.append "CXXFLAGS", "-D_LIBCPP_DISABLE_AVAILABILITY" if MacOS.version < :tahoe
      ENV.append "LDFLAGS", "-L#{llvm.opt_lib}/c++ -Wl,-rpath,#{llvm.opt_lib}/c++"
    end

    system "cmake", "-S", ".", "-B", "build", "-G", "Ninja", *std_cmake_args,
           "-DFETCHCONTENT_TRY_FIND_PACKAGE_MODE=ALWAYS",
           "-DFETCHCONTENT_FULLY_DISCONNECTED=ON",
           "-DXIBE_USE_MIMALLOC=OFF",
           "-DXIBE_BUILD_TESTS=OFF",
           "-DXIBE_COMPILER_CACHE=OFF",
           "-DMAYA_NATIVE_TUNING=OFF",
           "-DMAYA_BUILD_EXAMPLES=OFF",
           "-DMAYA_BUILD_TESTS=OFF"
    system "cmake", "--build", "build", "--target", "xibe"
    bin.install "build/xibe"
    bin.install_symlink "xibe" => "agentty"

    # These parts are compiled into the program.
    %w[
      acp-cpp
      claybin
      jsonrpc-cpp
      maya
      maya/third_party/jaal
      mcp-cpp
      mcp-cpp/third_party/tree-sitter
      mcp-cpp/third_party/tree-sitter-bash
      mcp-cpp/third_party/tree-sitter/src/unicode
      rag-cpp
      richpaste
    ].each do |dir|
      doc.install "third_party/#{dir}/LICENSE" => "LICENSE.#{File.basename(dir)}"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/agentty --version")
    (testpath/"fixture.txt").write "Homebrew native file tool fixture\n"
    messages = [
      { jsonrpc: "2.0", id: 1, method: "initialize",
        params: { protocolVersion: "2025-11-25", capabilities: {},
                  clientInfo: { name: "homebrew", version: "1.0" } } },
      { jsonrpc: "2.0", method: "notifications/initialized" },
      { jsonrpc: "2.0", id: 2, method: "tools/call",
        params: { name: "read", arguments: { path: (testpath/"fixture.txt").to_s } } },
    ]
    Open3.popen2(bin/"agentty", "mcp-serve", err: (testpath/"mcp.log").to_s) do |stdin, stdout, server|
      stdin.puts messages.map(&:to_json)
      stdin.flush
      # The server drops unanswered calls when stdin closes, so wait for the answer first.
      response = Timeout.timeout(30) do
        stdout.each_line.lazy.map { |line| JSON.parse(line) }.find { |entry| entry["id"] == 2 }
      end
      refute_nil response
      result = response.fetch("result")
      refute result["isError"]
      assert_match "Homebrew native file tool fixture", result.fetch("content").first.fetch("text")

      stdin.close
      assert server.join(30), "The server did not exit after stdin closed"
      assert_predicate server.value, :success?
    ensure
      Process.kill("KILL", server.pid) unless server.join(1)
    end
  end
end
