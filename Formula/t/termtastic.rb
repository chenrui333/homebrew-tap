class Termtastic < Formula
  desc "Meshtastic console client"
  homepage "https://github.com/acelot/termtastic"
  url "https://github.com/acelot/termtastic/archive/refs/tags/v1.8.0.tar.gz"
  sha256 "3f7837165863392f4374d2c66538135e067defd6d0192631d823f2a60f9f738f"
  license "GPL-3.0-only"
  head "https://github.com/acelot/termtastic.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f483381d9c0cfaf20cd894a9640e599f60c6f35b7b114c110db17ad0360562b4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f78fdcc6bba54a1ced96cf01a5d20bd9a32d6375c8daeaac77ca59d950297c76"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "23223ed6a47a4ccedc1db4cf969626f30a965f6d12ae827353866cff66416494"
    sha256 cellar: :any,                 arm64_linux:   "1a74b973c9e0b1afac8786b36af9fef0b09fa8e0ad042c9569efc4a54bf6215a"
    sha256 cellar: :any,                 x86_64_linux:  "85f06026f66c4883bd2778403938162e37908115523399540c77e00e7c0afc5c"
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
