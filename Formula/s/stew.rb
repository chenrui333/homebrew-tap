class Stew < Formula
  desc "Independent package manager for compiled binaries"
  homepage "https://github.com/marwanhawari/stew"
  url "https://github.com/marwanhawari/stew/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "2db80b84a91026d64e32e99e66c595c81dbe1cedbecb1648ef889036a742ecab"
  license "MIT"
  head "https://github.com/marwanhawari/stew.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8092e08822c3f99b87b343fcba23459f7887d2d552bb2c93e25e9b3bfe122dbd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4ec41141a74153db0d4941b05ef8073b68726735f8292dde4fe6a23a7d542e1e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4ec41141a74153db0d4941b05ef8073b68726735f8292dde4fe6a23a7d542e1e"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "3f24bc47d297fae21408c66dec502b7d7d711b7404532a5c0e41b29489b9f8a1"
    sha256 cellar: :any,                 x86_64_linux:  "ceef9c144a44c155f3e9c4e569e766fd789b79a305f5e9ac3e9c6ea27f0d8280"
  end

  depends_on "go" => :build

  deny_network_access!

  def install
    system "go", "build", *std_go_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/stew --version")

    stew_path = testpath/"stew"
    stew_bin = testpath/"stew-bin"
    (testpath/".config/stew/stew.config.json").write JSON.generate(stewPath: stew_path, stewBinPath: stew_bin)
    (stew_path/"Stewfile.lock.json").write <<~JSON
      {
        "os": "linux",
        "arch": "amd64",
        "packages": [
          {
            "source": "github",
            "owner": "junegunn",
            "repo": "fzf",
            "tag": "0.29.0",
            "asset": "fzf-0.29.0.tar.gz",
            "binary": "fzf",
            "url": "https://example.com/fzf-0.29.0.tar.gz",
            "binaryHash": ""
          }
        ]
      }
    JSON
    (stew_path/"pkg/fzf-0.29.0.tar.gz").write "asset"
    (stew_bin/"fzf").write "binary"

    assert_match "fzf:junegunn/fzf@0.29.0", shell_output("#{bin}/stew list --tags")
    assert_match "Successfully uninstalled", shell_output("#{bin}/stew uninstall fzf")
    refute_path_exists stew_bin/"fzf"
    assert_match "No binaries are currently installed", shell_output("#{bin}/stew uninstall fzf 2>&1", 1)
  end
end
