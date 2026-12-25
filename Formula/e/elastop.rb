class Elastop < Formula
  desc "HTOP for Elasticsearch"
  homepage "https://github.com/acidvegas/elastop"
  url "https://github.com/acidvegas/elastop/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "c7d25978f396f8b86cb1f058cab5ef7d850fb1779f11da578ccc56c4c219d64f"
  license "ISC"
  head "https://github.com/acidvegas/elastop.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f5a43718fef818cc980aaac85de8a46b1989f9e8017e9013ceb0474781b141d2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6bef27a8ba996bb005261ed8e822dcb39d665d24e522bb07f24648c1497f4683"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6bef27a8ba996bb005261ed8e822dcb39d665d24e522bb07f24648c1497f4683"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "2c0524c73832e534c4c5fc40009651654dbe1a293ea3282a7dafcbf77d412da2"
    sha256 cellar: :any,                 x86_64_linux:  "ebfb170f9f03d61f65957eb4f276257740d77f6159d0c3cea7bb2561a7778eef"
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
