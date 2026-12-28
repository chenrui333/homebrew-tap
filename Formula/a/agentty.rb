class Agentty < Formula
  desc "Terminal AI pair programmer written in modern C++"
  homepage "https://github.com/xibe-ai/xibe"
  # Upstream renamed agentty to xibe; the old repository no longer contains the source.
  url "https://github.com/xibe-ai/xibe.git",
      tag:      "v0.9.85",
      revision: "ed6a85ebffe25d55a4b8c1926cf544f275136f35"
  license "MIT"
  revision 1
  head "https://github.com/xibe-ai/xibe.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6e44074731b187e849847c8c9fe0ddffad515f9efb46921babd006b849fa47ee"
    sha256               arm64_tahoe:   "3683118a541b6a9cac02297057c39ab164779f8e07fa78feee82b70e8c92ebc9"
    sha256               arm64_sequoia: "ff00aee2613f3765b81e7011f07c405ca21843e9834712cd2a5340effe03f4e9"
    sha256 cellar: :any, arm64_linux:   "3e838b190fe762deb86f1240015384e13f891aa5089ab672e763911081ec54b7"
    sha256 cellar: :any, x86_64_linux:  "7daeee19f1262feb7edcfc0ec8b459c8671ad22ed7fe89b72b7c2710a9da2315"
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
