# framework: bubbletea
class Pipeform < Formula
  desc "Terraform runtime TUI"
  homepage "https://github.com/magodo/pipeform"
  url "https://github.com/magodo/pipeform/archive/refs/tags/v0.2.1.tar.gz"
  sha256 "0b251f3d0d259b0e3d15b08b95567f3eef123afae9c3d0e20107cd6f08aa6278"
  license "MPL-2.0"
  revision 1
  head "https://github.com/magodo/pipeform.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3301472e5257f6b64741efe577ca3c89dea3e1b8092fb937f886c450caab4f32"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "2a2ea11efd024d2f3a72e4a84f5e84f8958d5ede3a1bb0d0bc01a73ac23ddf07"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9d3c6a7966af961ac299f3e7a0928f4f812e47bfc70142a81e3e1e8c04ecc9b0"
    sha256 cellar: :any,                 arm64_linux:   "fa6cd9b79942dfdce07f9237b49a4eb66b7624c53774bb4ce6299a10a75ebfd5"
    sha256 cellar: :any,                 x86_64_linux:  "a8cda09fc912dbfc9194f068bc306b0c48856f7f75ca0250b39e091e3300eca8"
  end

  depends_on "go" => :build

  on_linux do
    depends_on "libx11" # loaded at runtime by golang.design/x/clipboard
  end

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    system "go", "build", *std_go_args
  end

  test do
    stream = <<~JSON
      {"@level":"info","@message":"Terraform will perform the following actions:"}
      {"@level":"info","@message":"Plan: 1 to add, 0 to change, 0 to destroy."}
    JSON

    tee_path = testpath/"output.jsonl"
    pipe_output("#{bin}/pipeform --plain-ui --tee #{tee_path}", stream, 1)
    assert_match "Terraform will perform", tee_path.read
  end
end
