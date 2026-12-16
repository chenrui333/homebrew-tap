class Gittop < Formula
  desc "Beautiful terminal UI for visualizing Git repository statistics"
  homepage "https://github.com/hjr265/gittop"
  url "https://github.com/hjr265/gittop/archive/refs/tags/v0.7.0.tar.gz"
  sha256 "b489b6cc1d4a94feb46cc6d24726828ffcaf7eee7b919678d72fe218b86facc8"
  license "BSD-3-Clause"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2e239744b90d492ec4645e61c197d4ad9e3857ae4c7518bae1ade7df34bc5e71"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "252478563fb6e40aefe6814e0ba6d12b683c0a3788edd011b27d2d9e69457542"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "252478563fb6e40aefe6814e0ba6d12b683c0a3788edd011b27d2d9e69457542"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "8829ba9485442ba7a7d6894c080760c4463270f146de180f63c5bfe98fabd252"
    sha256 cellar: :any,                 x86_64_linux:  "22509cc677dcb8dc761acce4d3a8c08a44a067d6d8934d2524d5618b680ccca1"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "."
  end

  test do
    system "git", "init"
    system "git", "config", "user.name", "Homebrew"
    system "git", "config", "user.email", "brew@example.com"
    (testpath/"README.md").write("hello from Homebrew\n")
    system "git", "add", "README.md"
    system "git", "commit", "-m", "init"

    command = if OS.mac?
      "printf 'q' | script -q /dev/null #{bin}/gittop #{testpath}"
    else
      "printf 'q' | script -qefc '#{bin}/gittop #{testpath}' /dev/null"
    end

    output = shell_output("#{command} 2>&1")
    assert_match "q", output
  end
end
