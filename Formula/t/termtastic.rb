class Termtastic < Formula
  desc "Meshtastic console client"
  homepage "https://github.com/acelot/termtastic"
  url "https://github.com/acelot/termtastic/archive/refs/tags/v1.8.1.tar.gz"
  sha256 "41cf80d8dfa23ec55ec7b8afbad82480424fceabddd8ab83839084c574e3b256"
  license "GPL-3.0-only"
  head "https://github.com/acelot/termtastic.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "60e260746386bc834f338c6e6082952780c0215ecae5402716060c00e5700587"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1e5b1f00e8a06229bba24f5fe50d791254ba763fb49deeb5d9b067d638868a14"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f8ace4966de596bb8d7d68a683b8f283b3ef56ff02e1548816fc7e6e6742dae0"
    sha256 cellar: :any,                 arm64_linux:   "d50dc89e0183299d6ab0d341a19275867ee3c579963f089a2ab7d2b758f3153d"
    sha256 cellar: :any,                 x86_64_linux:  "d67e02dc65cc971f301cd3d097b82158a30f1a6157e21ad17613bb7245e3192a"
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
