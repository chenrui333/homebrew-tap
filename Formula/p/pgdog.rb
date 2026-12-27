class Pgdog < Formula
  desc "Automatic sharding for PostgreSQL"
  homepage "https://pgdog.dev/"
  url "https://github.com/pgdogdev/pgdog/archive/refs/tags/v0.1.69.tar.gz"
  sha256 "5d5737d0217b1667f475da9782b8b8eb577bd5f67640be50fc067640ebcce6de"
  license "AGPL-3.0-only"
  revision 1
  head "https://github.com/pgdogdev/pgdog.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "dac43a7e61c54bd5b6ee10123306fbc64f4510363929069a499a113bedacb5b3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "8a4de883ee2aa19a1e7ee0e259c870068084dff5a5b6ebc4b48665c8a4275e11"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "edf0f05c3a389227bb6ff6d5226d4204a40a50bcfcfe2f8b027016ddb90553c0"
    sha256 cellar: :any,                 arm64_linux:   "d98ccb6cf9e75e15e06d69bd54907caa00c74d803c5058d03f29b90c03bc8c0c"
    sha256 cellar: :any,                 x86_64_linux:  "5774d96b43e8ebb650b4b08c31e528f33b561002fbbfe9592c8dfc508229b31a"
  end

  depends_on "cmake" => :build
  depends_on "icu4c@79" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "bison" => :build
  uses_from_macos "flex" => :build
  uses_from_macos "llvm" => :build # for libclang, used by bindgen
  uses_from_macos "perl" => :build

  on_linux do
    depends_on "readline" => :build
    depends_on "zlib-ng-compat" => :build
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["SDKROOT"] = MacOS.sdk_path if OS.mac?
    ENV["GIT_HASH"] = version.to_s unless build.head?
    if OS.linux?
      # Use Homebrew's toolchain instead of the upstream Linux image's clang and mold.
      # Without `+lse`, the program picks its atomic instructions at run time and also works on ARMv8.0.
      inreplace ".cargo/config.toml", <<~TOML, ""
        [target.x86_64-unknown-linux-gnu]
        linker = "/usr/bin/clang"
        rustflags = ["-C", "link-arg=--ld-path=/usr/bin/mold"]

        [target.aarch64-unknown-linux-gnu]
        linker = "/usr/bin/clang"
        rustflags = [
            "-C",
            "link-arg=--ld-path=/usr/bin/mold",
            "-C",
            "target-feature=+lse",
        ]
      TOML
    end

    system "cargo", "install", *std_cargo_args(path: "pgdog")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pgdog --version")

    (testpath/"pgdog.toml").write <<~TOML
      [[databases]]
      name = "postgres"
      host = "127.0.0.1"
      port = 5432
    TOML
    (testpath/"users.toml").write <<~TOML
      [[users]]
      name = "postgres"
      database = "postgres"
      password = "test-fixture"
    TOML
    assert_match "config valid", shell_output("#{bin}/pgdog configcheck 2>&1")
  end
end
