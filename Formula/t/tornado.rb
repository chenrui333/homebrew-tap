class Tornado < Formula
  desc "SQLite explorer with Vim key bindings"
  homepage "https://codeberg.org/ozeye/tornado"
  url "https://codeberg.org/ozeye/tornado/archive/v0.6.0.tar.gz"
  sha256 "faa383efa53eaeb56349f8b55d77626ed453b804705ffed1851ac741f0683eb6"
  license "MIT"
  head "https://codeberg.org/ozeye/tornado.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "345fa2970aef04cc36f39b5ddc82918e43983bbecab148951d43d98cd051f9f9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d6bed8423e5ca6be20ab8763199a182b59a491beb9db7207b912e9adbe84161e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d6bed8423e5ca6be20ab8763199a182b59a491beb9db7207b912e9adbe84161e"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "1de06521e916988a5eee6d26012111fb6c41bd2803e740b5de87fb4775a58b23"
    sha256 cellar: :any,                 x86_64_linux:  "38a8354daa5d79f8ca1bad6a0288f6c80c935753ff1161b32beee7a84c163c07"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/tornado"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tornado --version")
    assert_match "flag provided but not defined", shell_output("#{bin}/tornado --invalid-option 2>&1", 2)
  end
end
