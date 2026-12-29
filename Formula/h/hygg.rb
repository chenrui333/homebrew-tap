class Hygg < Formula
  desc "Simplifying the way you read. Minimalistic Vim-like TUI document reader"
  homepage "https://github.com/kruseio/hygg"
  url "https://github.com/kruseio/hygg/archive/refs/tags/0.1.27.tar.gz"
  sha256 "6742c957ca595c68bc94c6c45fd3497ce35eceb03672422494f9428d5ebb9f33"
  license "AGPL-3.0-only"
  head "https://github.com/kruseio/hygg.git", branch: "main"

  # Upstream also tags its model files, for example `ocr-models-v1.0`.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ffe2ae007bcd75c351232371777cd80f7ba01c98615aea27cc4625082584e717"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "89112cb380cbf15e75f123d493e95504932f6ba6aefee4193488b3f0e26bb16d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "086f6067341f23d2bc05f3258348ea228395419aad4cd9adf4d4f0aca87d909a"
    sha256 cellar: :any,                 arm64_linux:   "0f4fa4e015a00b720c140ff8e20a6581f540f55bec12f5c5cdd1957c500f6fe9"
    sha256 cellar: :any,                 x86_64_linux:  "0f2f7019a762c0afe0d1f0f3906c79db27fe0f328eb7ae0d2b51dcb46e4c41fe"
  end

  depends_on "rust" => :build
  depends_on "ocrmypdf"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "packages/hygg")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/hygg --version")
    assert_match "Available demos", shell_output("#{bin}/hygg --list-demos")
  end
end
