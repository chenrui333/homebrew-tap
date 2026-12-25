class Mandible < Formula
  desc "Interactive reference for installed command-line tools"
  homepage "https://github.com/AS-FOSS/mandible"
  url "https://github.com/AS-FOSS/mandible/archive/refs/tags/v0.9.2.tar.gz"
  sha256 "47d44b2fcb52de5611bc14c96f74f48261bb59f3a0569748c03ab6485f363f06"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/AS-FOSS/mandible.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4e4501a58b9f34f95662ef802380c70403e24ef76ae68b0295a3bfa1395783ed"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "497c7f6726ec8251dfcbe1cd43d982bcc5f19f541089e24bb4607902c6658257"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3166c5d2cb1b6764a845d1051cf75f4c841631b45a1810a0c8652ad70efb6f5b"
    sha256 cellar: :any,                 arm64_linux:   "feb5a0a4495bb49e2b5b4fc5fd4ce61016740a0cfdd3b5a8034b491e998d7473"
    sha256 cellar: :any,                 x86_64_linux:  "449a1b59a1daa8a79251bb95b861a59d710798835438be76ce7257b08437b18a"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "mandible")
    generate_completions_from_executable(bin/"mandible", "--completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mandible --version")
    output = shell_output("#{bin}/mandible 2>&1", 2)
    assert_match "no tool given", output
  end
end
