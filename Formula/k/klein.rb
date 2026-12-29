class Klein < Formula
  desc "Terminal-based text editor with IDE-like features"
  homepage "https://github.com/Adarsh-codesOP/Klein"
  url "https://github.com/Adarsh-codesOP/Klein/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "f3e294063386d5a0eacba0706cdee56b5a476caed2e7d11a7badb5eeb4df5e15"
  license "Apache-2.0"
  revision 1
  head "https://github.com/Adarsh-codesOP/Klein.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7ebdad80a34d0b0c00998859a65c0cab0cea335f1efae9ce07ab0c14b2635f63"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "52ea78d3461a40d46f87b164edf05008364f5f2605827d7c45c79fcd3f2e86d6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "03166d815a543286cf4a1e7fb2b421cc625757c2ba6e67813ef8d4cc92c5c0e0"
    sha256 cellar: :any,                 arm64_linux:   "42d284c15f74fda4530267020c04057ff63e59541533aa526d09a398f034f8ac"
    sha256 cellar: :any,                 x86_64_linux:  "7ff72fec702182362eafccc50e19cb19fa80f40e4ea7263ce2b9a57050cc0756"
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "libxcb"
    depends_on "libxkbcommon"
  end

  deny_network_access!

  def fetch
    # Fix the stale klein-ide version in the v0.6.0 lockfile (Cargo.toml is 0.6.1).
    # TODO: Remove in the next release; fixed upstream on main.
    inreplace "Cargo.lock", "name = \"klein-ide\"\nversion = \"0.5.0\"", "name = \"klein-ide\"\nversion = \"0.6.1\""
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", "--bin", "klein", *std_cargo_args
  end

  test do
    assert_match "terminal-based text editor built in Rust", shell_output("#{bin}/klein --help")

    (testpath/"test.txt").write("hello from klein\n")

    out_r, out_w = IO.pipe
    script_args = if OS.mac?
      ["script", "-q", "/dev/null", bin/"klein", testpath/"test.txt"]
    else
      ["script", "-q", "-c", "#{bin}/klein #{testpath}/test.txt", "/dev/null"]
    end

    pid = spawn({ "TERM" => "xterm-256color" }, *script_args, out: out_w, err: out_w)
    out_w.close
    sleep 2
    Process.kill("INT", pid)
    Process.wait(pid)

    transcript = out_r.read
    assert_match "?1049h", transcript
    assert_operator transcript.bytesize, :>, 1000
  end
end
