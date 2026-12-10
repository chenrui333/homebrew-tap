class Termtastic < Formula
  desc "Meshtastic console client"
  homepage "https://github.com/acelot/termtastic"
  url "https://github.com/acelot/termtastic/archive/refs/tags/v1.5.0.tar.gz"
  sha256 "455bf5efb4b60cb14fedfe9a314ce4cb929dad6aa871cde13cb588402a5628ea"
  license "GPL-3.0-only"
  head "https://github.com/acelot/termtastic.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "382cff5140367785f5787f9ca2f5b9b6136446b4450aa8f0e9acb66349496e8d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "2f3f457a4fc5890ebed0a59279db1a681369b13cad53fe4ae771fa0fa7c59328"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d86b33bbc5e96c74dafc91d0de439f1c2b05c86e22009642cdb5d8f72178422c"
    sha256 cellar: :any,                 arm64_linux:   "f466e68066b3feb7498e1347047b19c0a48c0a564ac4178301c70fc55b8e96bf"
    sha256 cellar: :any,                 x86_64_linux:  "73e8164f7c6ce5ae5823bd124c247b7140b0a1c42d9208bcedf8f5a15dabfc86"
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
