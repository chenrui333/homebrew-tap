class Rgx < Formula
  desc "Terminal regex tester with real-time matching and multi-engine support"
  homepage "https://github.com/brevity1swos/rgx"
  url "https://github.com/brevity1swos/rgx/archive/refs/tags/v0.14.6.tar.gz"
  sha256 "39cc669f25eac084f2735f5f4e1b88c6b77ed8f7123725bfb5c102f2bd216629"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/brevity1swos/rgx.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "bce0c66a81c8c80773deb6ddc7f45ff0bd992b5331aff9cd8ea7cf5683c58d72"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e3f2334fdfca5fed794139abe383a600813ed0951dc8933ac205489f9a784628"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2156dafdf85ed5dec746c91a449bba29528474b88561327ee7f0291a31bab18e"
    sha256 cellar: :any,                 arm64_linux:   "55aa653a80eecf768018e528fd07da38af4b6847722e932449d2ef0b4971261e"
    sha256 cellar: :any,                 x86_64_linux:  "3964d1a03919242630657f5dd1aeb50f713e2fc09054a052bfc4ec6e3a4a6017"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"rgx", "--completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rgx --version")

    assert_equal "42\n99\n", shell_output("#{bin}/rgx -p -t 'hello 42 world 99' '\\d+'")
    assert_equal "3\n", shell_output("#{bin}/rgx -p -c -t 'a1 b2 c3' '\\d+'")
  end
end
