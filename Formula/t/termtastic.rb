class Termtastic < Formula
  desc "Meshtastic console client"
  homepage "https://github.com/acelot/termtastic"
  url "https://github.com/acelot/termtastic/archive/refs/tags/v1.1.1.tar.gz"
  sha256 "4084073f288442584c7cbf617cf08aaaed3a05a561f6f4e1c3e4cbc0cfdd6779"
  license "GPL-3.0-only"
  head "https://github.com/acelot/termtastic.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d52c716ab269417901e3c694d74819831fb2cf05708eece228e9ecf05ab518bc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f2952960e9121043d91111c5864fd94a632108f43252ab83a9da78241c6f9ba7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2be948d4b11a6911009851f56c8840b48fa64acf0b6ffc79c194905169d0a4b3"
    sha256 cellar: :any,                 arm64_linux:   "a8236cd2526dbbbb83f9f903fd9ce82841b446047a2ba7a65d3e9159e84b89d3"
    sha256 cellar: :any,                 x86_64_linux:  "92dc770e8d70f2f3ffb80a43fc9c7ddcafb8733df2c0998d5a63175f8febf09b"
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
