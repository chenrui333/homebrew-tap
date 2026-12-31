class Clickhousectl < Formula
  desc "CLI for ClickHouse: local and cloud"
  homepage "https://github.com/ClickHouse/clickhousectl"
  url "https://github.com/ClickHouse/clickhousectl/archive/refs/tags/v1.0.1.tar.gz"
  sha256 "baa79077d9a91dd566fb3f1f14de2ce12e0aa7666b50fc27104ce03d8ca3a7d0"
  license "Apache-2.0"
  head "https://github.com/ClickHouse/clickhousectl.git", branch: "main"

  # Upstream also tags dated `experimental` builds.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e9eeba4e1cf27122a6315f1d84abb4956332e416513a9976d893f5765cf59e96"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "877373e92fdbe4d1c11a471c438e105617878a49b3280994ee9a6537dd65e8f8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "84d9c76d618553f49c3b5a675e9c2b8ed0cb7f3fc6cb1f1b440fbf986632b1dd"
    sha256 cellar: :any,                 arm64_linux:   "30f9974bc6872b8a1265ec847741a095a325bb2f77df306e2fbcc492f76205f3"
    sha256 cellar: :any,                 x86_64_linux:  "d898d73fb04c5b5cbc253aca3f3735b8a29b5f1ce3f0a3f5a8b1bf1b7cf382db"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/clickhousectl")
  end

  test do
    ENV["DO_NOT_TRACK"] = "1"

    assert_match version.to_s, shell_output("#{bin}/clickhousectl --version")

    output = shell_output("#{bin}/clickhousectl cloud auth status")
    assert_match "Not configured", output
  end
end
