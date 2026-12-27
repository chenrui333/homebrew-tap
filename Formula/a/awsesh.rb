class Awsesh < Formula
  desc "TUI for AWS SSO session management"
  homepage "https://github.com/elva-labs/awsesh"
  url "https://github.com/elva-labs/awsesh/archive/refs/tags/v1.6.2.tar.gz"
  sha256 "0f01ac6aa50af28d61ae209eb232a160c4ed215d50c9363ebb692bda897c18ee"
  license "MIT"
  head "https://github.com/elva-labs/awsesh.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "87086541027d05c6a72a5d6bbc425446c46c7ebb8190d9812e23cbaac1471072"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "87086541027d05c6a72a5d6bbc425446c46c7ebb8190d9812e23cbaac1471072"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:  "87086541027d05c6a72a5d6bbc425446c46c7ebb8190d9812e23cbaac1471072"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "9d8d0e214c4914cc89cbae9b13a038433154e6b12f15306f1d1005c67a45ca0f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "40dc8ad43b322ffd9e6929de3af0c0eaaf436c86d80ef16384ae226312b4fc8f"
  end

  depends_on "bun" => :build

  on_linux do
    # The standalone executable embeds the brewed Bun runtime, which links ICU.
    depends_on "icu4c@79"
  end

  deny_network_access!

  def fetch
    system "bun", "install", "--frozen-lockfile", "--ignore-scripts"
  end

  def install
    cd "packages/awsesh" do
      # On Linux, `--single` also selects the musl target, which downloads another Bun runtime.
      inreplace "script/build.ts", "item.arch !== process.arch)", "item.arch !== process.arch || item.abi)"
      system "bun", "run", "script/build.ts", "--single", "--skip-install"
      # NOTE, upstream also installs this binary as sesh, but it would clash with https://github.com/joshmedeski/sesh
      # see discussions in https://github.com/elva-labs/awsesh/issues/34
      bin.install Dir["dist/awsesh-*/bin/awsesh"]
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/awsesh --version")

    ENV["XDG_CONFIG_HOME"] = testpath/"config"
    (testpath/"config/awsesh/sessions/brew.json").write <<~JSON
      {
        "name": "brew",
        "startUrl": "https://brew.awsapps.com/start",
        "ssoRegion": "eu-north-1",
        "defaultRegion": "eu-west-1"
      }
    JSON
    session = JSON.parse(shell_output("#{bin}/awsesh sessions --json")).fetch(0)
    assert_equal ["brew", "eu-north-1", false], session.values_at("name", "ssoRegion", "authenticated")
  end
end
