class Termtastic < Formula
  desc "Meshtastic console client"
  homepage "https://github.com/acelot/termtastic"
  url "https://github.com/acelot/termtastic/archive/refs/tags/v1.1.1.tar.gz"
  sha256 "4084073f288442584c7cbf617cf08aaaed3a05a561f6f4e1c3e4cbc0cfdd6779"
  license "GPL-3.0-only"
  head "https://github.com/acelot/termtastic.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2fb1ba07fbc6c8108bfd2d2dee725f841a5dba6daaced968919f746b89739b9d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "174f1838fc5f1d42aca935dad926395c981171b1eaa6ebcb1698e8e71b2f21e2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d02099e696c877fc0f45996c23fb0c932bab341754de341faeaace07d994d34d"
    sha256 cellar: :any,                 arm64_linux:   "6ceab8e2769aaa7514d7f2a03e524c9d63a5186d7e34cc5baa8ce8bb407d2c0a"
    sha256 cellar: :any,                 x86_64_linux:  "523c754adaeb31a610b483fbfdee71eef76dbb185c4920a79de5a6cd5785b606"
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
