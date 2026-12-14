class Rgx < Formula
  desc "Terminal regex tester with real-time matching and multi-engine support"
  homepage "https://github.com/brevity1swos/rgx"
  url "https://github.com/brevity1swos/rgx/archive/refs/tags/v0.14.4.tar.gz"
  sha256 "36b3af13ad865ddff28027abebad5fc683c3364a08a57a1341b25b0efb86247f"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/brevity1swos/rgx.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e92a66be185a9272061d1d1b6afcc59f9a0af8d0c2a7a20da1eb9a0cab801ac7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "27814b852b575d192873e11a5dc9f7d486eb640d02c647c41d09cc5d89a75e98"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "7561cbb1ea2bdc790e0fcec5daa75a716bd81b6139ed47c9bdc30b59cce6760e"
    sha256 cellar: :any,                 arm64_linux:   "13802d291ff8bd38dce97bef919d28b72c73ff10a36543d4263371ea0bc93fcd"
    sha256 cellar: :any,                 x86_64_linux:  "5263733ff797a2e82ca1bce65b4fab83f7dd1d38925be5a2ee2d161cdff2e65c"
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
