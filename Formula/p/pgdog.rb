class Pgdog < Formula
  desc "Automatic sharding for PostgreSQL"
  homepage "https://pgdog.dev/"
  url "https://github.com/pgdogdev/pgdog/archive/refs/tags/v0.1.68.tar.gz"
  sha256 "5a5e09c5bcf45551676dfbb163fcbd267f381b90fc13e257d07088fdfd995673"
  license "AGPL-3.0-only"
  head "https://github.com/pgdogdev/pgdog.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "64d52f790d07aa9c651b40110f3f63d05688798d46c1cde06816259ea43076fa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "89a107b23ff06bbdb2c1674c92890c4e72b020969e8d63d4a592f1fe4c8992fc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "67bb86d5d5da6fedafbb746edb14a581c49e19b1057380726cdda2e5cdafd4a8"
    sha256 cellar: :any,                 arm64_linux:   "81564c82f246e459ce5d61d438b2817765aca150b3c79e0c2b39993d01d8a9e6"
    sha256 cellar: :any,                 x86_64_linux:  "84b3a5f81d4a53e08a990086e403a8b0b1422884b7c01d21af0c64fe9facc479"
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
