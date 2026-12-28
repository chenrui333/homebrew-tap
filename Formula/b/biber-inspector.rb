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
    manifest_sha256 "faec86e76d3c898c0a3952447ff90721c3e602ba1880ffc128d21f99aefa7498"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "135ba3edfd02854d0f2fb822df5fb3033aa4fb0cbc6671d627ded73dabf934af"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d6c6043b6ebf1b619f5065909b66800c31f462d54a15a137597c87067526e3e9"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "3ffd950fa2a65b07ba80a83ccb4738cfed8c882d06c767960f83d119bdd7b115"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "0767d72a88c8be9cbb5c5b4adc94576ecbc78043e237d91a6cf58047711efc8c"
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
