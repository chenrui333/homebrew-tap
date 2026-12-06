class Dvm < Formula
  desc "Deno Version Manager"
  homepage "https://github.com/justjavac/dvm"
  url "https://github.com/justjavac/dvm/archive/refs/tags/v1.11.7.tar.gz"
  sha256 "c3e3954f4fb6053c9ff411bb6a76491e0505ca89ade98a7f49b314830b471300"
  license "MIT"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7d99781d7a71c51b820093d25d8d329e51ead19ee0f7e347f5e4f9ee320caa6d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c7afe0ae066f959e2962e42c0afd0bc2265493b47dcdf264272817198c3c9ddb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c3e912cb0ef40b846529ab7a1dbabf0a981c6af300d83bfcbb43b042f70e2c1f"
    sha256 cellar: :any,                 arm64_linux:   "f72da4b03282735aaca61d54e7b51fd95c48b98a3ab6618cf781746179fd20ce"
    sha256 cellar: :any,                 x86_64_linux:  "c33534393c1f26c9bf32debe05213c9f577001d22931fc2b95e1b8a6eee3af3b"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4" => :build
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["OPENSSL_DIR"] = formula_opt_prefix("openssl@4") if OS.linux?
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"dvm", "completions")
  end

  test do
    output = shell_output("#{bin}/dvm info")
    assert_match "dvm #{version}", output
    assert_match(/^deno\s+\S+$/, output.lines[1].chomp)
    assert_match "dvm root #{Dir.home}/.dvm", output

    assert_match version.to_s, shell_output("#{bin}/dvm --version")
  end
end
