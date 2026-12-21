class Elastop < Formula
  desc "HTOP for Elasticsearch"
  homepage "https://github.com/acidvegas/elastop"
  url "https://github.com/acidvegas/elastop/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "c7d25978f396f8b86cb1f058cab5ef7d850fb1779f11da578ccc56c4c219d64f"
  license "ISC"
  head "https://github.com/acidvegas/elastop.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 1
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b67ef016e584156b41e1d243fc1ce5d55933906095c704f37d05cbac28b515f4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b67ef016e584156b41e1d243fc1ce5d55933906095c704f37d05cbac28b515f4"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:  "b67ef016e584156b41e1d243fc1ce5d55933906095c704f37d05cbac28b515f4"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "2656c74b66ba8861ae9128656dfdc5c3d08c8c724ca986631270f8a6f27c59d6"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "74633176205d935a845abe8c6282d2a20b2e90683bc9119e707e67ea1b949ea3"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    output = shell_output("#{bin}/elastop -apikey key -user elastic 2>&1", 1)
    assert_match "Error: Cannot use multiple authentication methods simultaneously", output

    (testpath/"ca.pem").write "not a certificate\n"
    output = shell_output("#{bin}/elastop -ca #{testpath}/ca.pem 2>&1", 1)
    assert_match "Error parsing CA certificate", output
  end
end
