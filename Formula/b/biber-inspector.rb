class BiberInspector < Formula
  desc "Binary inspector written in Zig"
  homepage "https://github.com/hrasityilmaz/Biber"
  url "https://github.com/hrasityilmaz/Biber/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "e23b5de32d9c8ce277418c7bf7b71c26ab1a4b9f99ba1fb93d22943fd832bd5d"
  license "MIT"
  revision 2
  head "https://github.com/hrasityilmaz/Biber.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4a6224d6333e1c09d902e5ae25afa6f2dbddfb0882c09844d12ccaf2a61fe7a2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "41704a9c1762f173ee81d787bf4a34cbb05d6069b9c11b78ea8eb09bb61179b4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1f7347fd0ec8f0dd5c84ef28719d94dc700a02d36e301c260be06e0aadfcadd9"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "13090d6fb938a305278c2cda20edaf28c328afd1bc39fa4ca3991e94cff3388f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "1bcaf0f7f39ec42e8e9f19136b286ea3a7598d36868c6fdcc3ceec4ec352ccc5"
  end

  depends_on "zig@0.16" => :build

  deny_network_access!

  def install
    system "zig", "build", *std_zig_args(release_mode: :safe)
    # The build also installs a developer tool that prints struct layouts.
    rm bin/"sizeof"
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    (testpath/"sample.bin").binwrite("biber")
    output = shell_output("#{bin}/Biber -f #{testpath}/sample.bin -dump 0 5 2>&1")
    assert_match "00000000  62 69 62 65 72", output

    output = shell_output("#{bin}/Biber -f #{testpath}/sample.bin -dump 99 1 2>&1")
    assert_match "offset outside file", output
  end
end
