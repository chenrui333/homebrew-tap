class PrsTui < Formula
  desc "Stay updated on GitHub pull requests from the terminal"
  homepage "https://github.com/dhth/prs"
  url "https://github.com/dhth/prs/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "04d66e40dcfc9188addb8771fae115aee6ff5ea3beba0a94bdf25fd5c32af44a"
  license "MIT"
  head "https://github.com/dhth/prs.git", branch: "main"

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
