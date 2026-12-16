class Papr < Formula
  desc "Terminal workspace for academic research"
  homepage "https://github.com/AfrozSaqlain/Papr"
  url "https://github.com/AfrozSaqlain/Papr/archive/refs/tags/v0.1.4.tar.gz"
  sha256 "5a3eabcd1453cbd7b7361077e650ce7525c3e9a1433d73ff97ce4c82b211b884"
  license "MIT"
  head "https://github.com/AfrozSaqlain/Papr.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ea60453fae6ee048ab2057f4a3e0337240e9d580adc4110a0613f4ad038dc0a6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "27224427776f6cd06228ed96e3031ceca9f327e2fc385130db872fbb3c852a92"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1598ccc7fe6a9024ae4bee7d630c029a13ebd3d29800e0a08ac47c9eab865d04"
    sha256 cellar: :any,                 arm64_linux:   "19ea93a10b71ffc874e5602d60ae539693fcbd0337459463fd1b74e22634256a"
    sha256 cellar: :any,                 x86_64_linux:  "e880f427e17233354cad74687b79c3994a6596bee17a9a3b73a0a12e7caf8910"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/papr")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/papr --version")
    output = shell_output("#{bin}/papr paths")
    assert_match "database:", output
    assert_match "projects:", output
  end
end
