class Termtastic < Formula
  desc "Meshtastic console client"
  homepage "https://github.com/acelot/termtastic"
  url "https://github.com/acelot/termtastic/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "e367b19113a6682a65a28460cf1e2ce4e98b323f686af24dc2672a286461f7c3"
  license "GPL-3.0-only"
  head "https://github.com/acelot/termtastic.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6c1c92fd6af1711dd5d8da76e7091d0ed62533b92185e0483a1e369dab6dd862"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "8c7668843f989e1b62917a8ee2322816c6386c84362d47f89b5e4f0d7c42eb79"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6206d4e022729fb9c4a8d739c0ebf4479f799b448dc8c0cd220a0156c7c02ccd"
    sha256 cellar: :any,                 arm64_linux:   "b8097b96f7c98e83d9fb1b2b2a51782b3689f8b553414d41a8c815956601c530"
    sha256 cellar: :any,                 x86_64_linux:  "c220de4d4bed61e0df7e194574e259b161dc83b8bbf13c36ddbfa68f9b131c59"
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
