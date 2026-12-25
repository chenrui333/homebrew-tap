class Stew < Formula
  desc "Independent package manager for compiled binaries"
  homepage "https://github.com/marwanhawari/stew"
  url "https://github.com/marwanhawari/stew/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "2db80b84a91026d64e32e99e66c595c81dbe1cedbecb1648ef889036a742ecab"
  license "MIT"
  head "https://github.com/marwanhawari/stew.git", branch: "main"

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
