class Papr < Formula
  desc "Terminal workspace for academic research"
  homepage "https://github.com/AfrozSaqlain/Papr"
  url "https://github.com/AfrozSaqlain/Papr/archive/refs/tags/v0.1.3.tar.gz"
  sha256 "f7e306e82fe75e1503dc4bdfe38ed75235aecb7530981f0986c157d6c7b965cf"
  license "MIT"
  head "https://github.com/AfrozSaqlain/Papr.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "39c33c44f7d58d1afea37508167d3d06abeb8e725cea0bcea9e837199224cb6c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "44bff1265d473d2ddc9e8582e11360c0f99c26e03e708314b27438341d74acaa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "eee167562661fca496d51ad580139ca2acfd10f151f2cfd926027ee8b9a3b922"
    sha256 cellar: :any,                 arm64_linux:   "49c30187ba0ba072281f644573de1fc641199472e627763c284d04cdec27ff41"
    sha256 cellar: :any,                 x86_64_linux:  "3d7b52333591c0040238902abacc3d03ea278050668b60c0226a4674add8b2f7"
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
