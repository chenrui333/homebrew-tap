class Pgdog < Formula
  desc "Automatic sharding for PostgreSQL"
  homepage "https://pgdog.dev/"
  url "https://github.com/pgdogdev/pgdog/archive/refs/tags/v0.1.68.tar.gz"
  sha256 "5a5e09c5bcf45551676dfbb163fcbd267f381b90fc13e257d07088fdfd995673"
  license "AGPL-3.0-only"
  head "https://github.com/pgdogdev/pgdog.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e666ff867240c710202d456ec65d87fdb8c2831e3d3409538cebe0dc2deab978"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "ba570712a0d3e1be6c11b1bc0c671de88e7219aada7d484917f2e9eda2319336"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "46cd6d21997a2d1a25eb4c498b4146649baf2529623559d0350c42cab0f30201"
    sha256 cellar: :any,                 arm64_linux:   "0f9f11b8078d9e9cfbf47348d840c8f6a9ae26bf90fa0accea6ef790d5c032dc"
    sha256 cellar: :any,                 x86_64_linux:  "03c635322b5cbe5ad01ff8a8a15b7cc0c21a1acf750249f1ca0c83b296e471cf"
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
