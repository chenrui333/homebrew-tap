class Swpui < Formula
  desc "Interactive search and replacement preview"
  homepage "https://github.com/beeb/swpui"
  url "https://github.com/beeb/swpui/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "baedd1d09973b07801d077d8b25b3da95d7f1bcffad81ed3b062b0a6cf40a706"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/beeb/swpui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "5ec9563af449ba2ca52f919b2231f2a337d4e7b8f5acb3f130a5e397639a5128"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "91e4c073188351544245ef6f4696e133b0969fa28d8d62037337add7a36ecdb7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9cb698be97aa1c296f696ab4537f2d4b5ea4f390016487f91522a641ff4b1172"
    sha256 cellar: :any,                 arm64_linux:   "94e5d576a49ca22a3dcfb318d730c05df2466d06a80c6ab62ce1d2866c8cafa8"
    sha256 cellar: :any,                 x86_64_linux:  "90995093885f959a1fd8837d00c1015b33e6d5de52979981eb9dbf6d53513f7b"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # TODO: Upstream does not expose a version command.
    # FIXME: Replace the startup error check when upstream adds a headless preview mode.
    (testpath/"swpui.log").mkpath
    output = shell_output("DEBUG=1 #{bin}/swp 2>&1", 1)
    assert_match "Is a directory", output
    assert_predicate testpath/"swpui.log", :directory?
  end
end
