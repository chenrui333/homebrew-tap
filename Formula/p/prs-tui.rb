class PrsTui < Formula
  desc "Stay updated on GitHub pull requests from the terminal"
  homepage "https://github.com/dhth/prs"
  url "https://github.com/dhth/prs/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "04d66e40dcfc9188addb8771fae115aee6ff5ea3beba0a94bdf25fd5c32af44a"
  license "MIT"
  head "https://github.com/dhth/prs.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "88273e1a010ad5239efb6e640d140de01f4f8a43afd42c483792ede4c1622109"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "41e7b68b1302743cfa6cd2e26dcc4bb30e9bacb9a6b2a94f67af0a1affe339f9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "41e7b68b1302743cfa6cd2e26dcc4bb30e9bacb9a6b2a94f67af0a1affe339f9"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "513d3e1ad55d2c813916c5f5216979585740569ba3839b0d8af74e05453ac641"
    sha256 cellar: :any,                 x86_64_linux:  "d3dcec571659d6b8f72667527374013335d30e77918ecdd863bafae8eb356e60"
  end

  depends_on "go" => :build
  depends_on "gh"

  conflicts_with "prs", because: "both install `prs` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser, output: bin/"prs")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/prs --version")

    (testpath/"prs.yml").write <<~YAML
      mode: repos
      repos:
        - homebrew
    YAML
    # Upstream prints command errors without a failing exit status.
    output = shell_output("#{bin}/prs --config-path prs.yml 2>&1")
    assert_match "Incorrect repo provided: homebrew", output
  end
end
