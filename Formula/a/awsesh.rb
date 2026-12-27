class Awsesh < Formula
  desc "TUI for AWS SSO session management"
  homepage "https://github.com/elva-labs/awsesh"
  url "https://github.com/elva-labs/awsesh/archive/refs/tags/v1.6.2.tar.gz"
  sha256 "0f01ac6aa50af28d61ae209eb232a160c4ed215d50c9363ebb692bda897c18ee"
  license "MIT"
  head "https://github.com/elva-labs/awsesh.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2e846d59a8857d988966c2dcfcd9f221c4c611fa4dd9de025865733412ffac8c"
    sha256 arm64_tahoe:   "36cf9a5f374a48614b93c5ad9368934d682cf7dfca7b959e3eeb75a792c0e6d9"
    sha256 arm64_sequoia: "b3fa4ef54df62a7c25f7beaca952d267e43b77b296a95943bf202f35c0eba2ba"
    sha256 arm64_linux:   "08db1b42ea0706b7589c460a7891d67808305908dd848e58e0409bb9f82de666"
    sha256 x86_64_linux:  "9b3bacf65cc3f6e95e186a0eed01eb4bd24a86f796cb33b35ee4bc0ba62534d4"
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
