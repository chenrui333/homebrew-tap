class Pgdog < Formula
  desc "Automatic sharding for PostgreSQL"
  homepage "https://pgdog.dev/"
  url "https://github.com/pgdogdev/pgdog/archive/refs/tags/v0.1.67.tar.gz"
  sha256 "28f925d9def38c34360818dbde0990cb65bf9e81accb07d359735a57f3ec237d"
  license "AGPL-3.0-only"
  head "https://github.com/pgdogdev/pgdog.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0131c62557a83319ba3aa88414386bccf30a9a5eaef471c3e1ff2befa3763cf1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f70beae074b911ed73b3c0d8d032668ebd7e43eed99e64ba493bd64068c51ecf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "49dec517315fd482d5d76310ba643388f3033393825825a9bed7e2c9591a53d0"
    sha256 cellar: :any,                 arm64_linux:   "00eb74f938bf98479a16acf9a6b342f8b991c8246d8ad7a6719e3acf5b1376bc"
    sha256 cellar: :any,                 x86_64_linux:  "ec5e290b8e3d0e813ab64d6dc03ade5f26c3fdf00effdbc608646a9c49dbcf7d"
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
      inreplace ".cargo/config.toml", <<~OLD, <<~NEW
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
      OLD
        [target.aarch64-unknown-linux-gnu]
        rustflags = ["-C", "target-feature=+lse"]
      NEW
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
