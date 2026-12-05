class Termtastic < Formula
  desc "Meshtastic console client"
  homepage "https://github.com/acelot/termtastic"
  url "https://github.com/acelot/termtastic/archive/refs/tags/v1.3.0.tar.gz"
  sha256 "fc62fd73c422a6fff96318247c1610292ed61d013fc1511875a245b42a5130c3"
  license "GPL-3.0-only"
  head "https://github.com/acelot/termtastic.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "630fb2b243f2dcd64bed6408ae0f1109f2e72910aeb2061647335968555d5de6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "298ba1bacdde84b5b9424f4bc46f01324cf11c6b1c10da77ca45104c7a6a753c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "18d025e02519f281a145a28d5fae321d3018dc46332a5b913fb5dee8606e2e93"
    sha256 cellar: :any,                 arm64_linux:   "ad002d52ecb1c84d76452207d22117d0ead9d2328ab8c4e21763f4fe0ac6ddcd"
    sha256 cellar: :any,                 x86_64_linux:  "5490a36fd4f270cab79dc4ad6e99746fc9513ca98aadd4ef886c20945a5dc217"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["GIT_REF_TYPE"] = "tag"
    ENV["GIT_REF_NAME"] = "v#{version}"
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/termtastic --version")

    # Fail before radio discovery by making the application data directory unwritable.
    (testpath/"blocked").write "not a directory"
    output = shell_output("XDG_DATA_HOME=#{testpath}/blocked #{bin}/termtastic 2>&1", 101)
    assert_match "initializing rolling file appender failed", output
  end
end
