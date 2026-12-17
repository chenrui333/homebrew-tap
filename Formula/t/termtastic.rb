class Termtastic < Formula
  desc "Meshtastic console client"
  homepage "https://github.com/acelot/termtastic"
  url "https://github.com/acelot/termtastic/archive/refs/tags/v1.7.0.tar.gz"
  sha256 "e4b41bf663eecdde137cdd4e7a2934c32fc5b4b186f92d0a8d272be0ac521d45"
  license "GPL-3.0-only"
  head "https://github.com/acelot/termtastic.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7605127ef750f9128ec29462f6c43ce5ba668acaf8ab46845517d2f5b5eb16c0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a0ebb9bbdada5d4e6e54b1d4973bc6776a73bed7350724410f3824bbdaef6f98"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0423b8ac217ed65355025d57c8c8a71c4d8c9ad42cf731ed018bf42a089423c3"
    sha256 cellar: :any,                 arm64_linux:   "7dd80696aadc761a3fc22bcba437d46b88d9cdf9e9aa5cf9fa044b7bc5bef750"
    sha256 cellar: :any,                 x86_64_linux:  "081645c2d3c7865e6e4fa31463c6c3ffb8a0dbd39ea6026d163f52ff32ae7d68"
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
