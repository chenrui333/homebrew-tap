class Dotr < Formula
  desc "Dotfiles manager that is as dear as a daughter"
  homepage "https://github.com/uroybd/DotR"
  url "https://github.com/uroybd/DotR/archive/refs/tags/v2.7.0.tar.gz"
  sha256 "239dfab8bfb1f27c21679638d96c9579076e7d0fbe090cd05449c43c5158efbb"
  license "MIT"
  head "https://github.com/uroybd/DotR.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "501d60d3c4c9a8f00eae226f15aabd16bed9b14ddf79c42be0a2094b99f42bfa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "40de9dddb76123e22ea9636d54e7989206b0ba545609f4040c4c9ffc4d3cef26"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f306f43b5a2c585eb326704eeee2bcc2f324f7ef2516288dbcb70a9c7caac174"
    sha256 cellar: :any,                 arm64_linux:   "9e94bf0c7c79812d7a5bab89fd3cfa0065b059a1d9866dc78313af97d1bdb29c"
    sha256 cellar: :any,                 x86_64_linux:  "6cc1300d3228e9ff35b25e9a7cdb28d09b0bae39043f9a589494f9253c5f6ba1"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"dotr", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dotr --version")

    system bin/"dotr", "init"
    assert_path_exists testpath/"config.toml"
    assert_path_exists testpath/".gitignore"
  end
end
