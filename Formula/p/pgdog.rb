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
    manifest_sha256 "a034d0208ded8c8e5bada5c22d727a103443eb51d5c7ef2f68057e59f663977f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "733e8d9dab540f1a72572c13c4fe16c031c05cae7ad26a74ad78b68a0a210855"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "00a18a50b92e5ee9c5a1d7f2e7d93d453efcefb074574c26436230799a384709"
    sha256 cellar: :any,                 arm64_linux:   "5539beaaf54775ac4a5c93663e42696ef9bd8e300be94b9b633c3e690de8c7e3"
    sha256 cellar: :any,                 x86_64_linux:  "7427fa9e58c3ae36e141f0b4aca75ffba42d622148aab6de8a46d2373d085867"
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
