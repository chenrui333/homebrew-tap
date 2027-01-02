class Termtastic < Formula
  desc "Meshtastic console client"
  homepage "https://github.com/acelot/termtastic"
  url "https://github.com/acelot/termtastic/archive/refs/tags/v1.8.4.tar.gz"
  sha256 "7897b384a5537e748e508ac5cb5494a9378060f74bb5021f690b393a7e81470e"
  license "GPL-3.0-only"
  head "https://github.com/acelot/termtastic.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b87835dd45aeff7a8bbf22f138fc41818cda0f35ac01b46640d04ef57f06f062"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "0ff1021075bcaa6ae2552d90af1afdbcad616b10923f8fcd551b988065b04a60"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3bad6ff9e03ea1c7dcc77ee4710bbd9c4e2217cedd661d524ff6b8e68da7f33a"
    sha256 cellar: :any,                 arm64_linux:   "511cd30e2ac77bc4c7863da4d51c90d90b4cfde502d3f310ae0ff0530b48e809"
    sha256 cellar: :any,                 x86_64_linux:  "304428e2b572fbe7c667c4c6e993412e0e943b767c936696dbcc7c4c61398792"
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
