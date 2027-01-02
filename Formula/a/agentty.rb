class Agentty < Formula
  desc "Terminal AI pair programmer written in modern C++"
  homepage "https://github.com/xibe-ai/xibe"
  # Upstream renamed agentty to xibe; the old repository no longer contains the source.
  url "https://github.com/xibe-ai/xibe.git",
      tag:      "v0.9.89",
      revision: "6f2d9606d812997cf439f813b5c0fee7947991ef"
  # Apache-2.0: acp-cpp, jsonrpc-cpp and mcp-cpp; Unicode-DFS-2016: the ICU headers in tree-sitter.
  license all_of: ["MIT", "Apache-2.0", "Unicode-DFS-2016"]
  head "https://github.com/xibe-ai/xibe.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b4559f9fa04809700ac013dbc56db8afab17fd97c4a784197a2437d8c1e01a25"
    sha256               arm64_tahoe:   "5c0735bd2ebdee27e2bdc3516105555a8e8a26e9a276cf2a3a9b5e467625cd12"
    sha256               arm64_sequoia: "988ea83e05254f3cb447409e92e03c2b789e32a4edb07d0b79fb55026032e9f8"
    sha256 cellar: :any, arm64_linux:   "5676d8bdd3b0917b51ba458fa2909cf535e72be178ce527b0ba0a21ade0f8393"
    sha256 cellar: :any, x86_64_linux:  "bf57a149fb9f7bb0488cac27a87e1182df10f7751f1745672fd86302ab97924e"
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
    output = pipe_output("#{bin}/agentty mcp-serve 2>#{testpath}/mcp.log",
                         messages.map(&:to_json).join("\n") + "\n", 0)
    responses = output.lines.map { |line| JSON.parse(line) }
    response = responses.find { |entry| entry["id"] == 2 }
    refute_nil response
    result = response.fetch("result")
    refute result["isError"]
    assert_match "Homebrew native file tool fixture", result.fetch("content").first.fetch("text")
  end
end
