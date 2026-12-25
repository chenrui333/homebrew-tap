class Termtastic < Formula
  desc "Meshtastic console client"
  homepage "https://github.com/acelot/termtastic"
  url "https://github.com/acelot/termtastic/archive/refs/tags/v1.8.3.tar.gz"
  sha256 "ed657515d3cc73cd0fe613505b789594ac9a916c5e19a75d7f28f1f2b5a742c8"
  license "GPL-3.0-only"
  head "https://github.com/acelot/termtastic.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "03bdee6ac4484d398aa3ecacaef82a7b9d9411dc2877768c873e8b717ab9144b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "ed4a6077a0a7240011c1d92089fedb9a022198f5625ab5689a97af3818eb5e56"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9f03a05d61cc18585b57000f9b0a5bbe6fbb0fc8e81f09d69d160b0e1c382d3a"
    sha256 cellar: :any,                 arm64_linux:   "49bbea6c5d337f33aa1a3d5d94aedcab14ac731f4f0d0fb83d262d1db8f56baa"
    sha256 cellar: :any,                 x86_64_linux:  "83794aaccfd4cc62ac92ea6a499811117b6e1f38885a191bddc53da8abc5cb1a"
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
