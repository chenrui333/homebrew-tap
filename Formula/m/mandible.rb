class Mandible < Formula
  desc "Interactive reference for installed command-line tools"
  homepage "https://github.com/AS-FOSS/mandible"
  url "https://github.com/AS-FOSS/mandible/archive/refs/tags/v0.9.3.tar.gz"
  sha256 "7a1ff479f687bfe6afdf094fcf6395cdf89475eaae9c580297d37ee8c0739f53"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/AS-FOSS/mandible.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e927929a96f0f0a62058857a7a5057bff08b581666787a37b8394d92fff85d43"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a5fa2a1d501deb59ed9218d6cfbd70120929f6a46bb0bb2fbc9e5e5296e2db65"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a9eb180748b29299e7a98b2117297c827ed309065ab83590166f2fe492d70503"
    sha256 cellar: :any,                 arm64_linux:   "8a599738796d8088bdc0bfe0db5de652a050bd59954e3dbb9c2cb298a80781a5"
    sha256 cellar: :any,                 x86_64_linux:  "c94fa1f38c4d956914f31fc998ea0e4415cbc5487a932ba6717177f0ac118d06"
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
