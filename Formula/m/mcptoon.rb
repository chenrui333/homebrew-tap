class Mcptoon < Formula
  include Language::Python::Virtualenv

  desc "Token-efficient MCP client and tool gateway"
  homepage "https://github.com/activeing123/mcptoon"
  url "https://files.pythonhosted.org/packages/18/07/70c197bc72fe3988240cc4ffdbcea8862b4644b98a0ef310a51bcf4ed70d/mcptoon-0.8.65.tar.gz"
  sha256 "2a333349ed9082ea9f34b28ed3779f320c25136267fc3b963dc2066fdf182006"
  license "Apache-2.0"
  head "https://github.com/activeing123/mcptoon.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c60e43412436c9489451a9d8bcfd42f31ebba7dbe065143526ab14d506532a7c"
    sha256 cellar: :any_skip_relocation, all: "60edf513982e02dd316e258d94e251212fe3cb5e1bc1d47c65d7584093b8ea72"
  end

  depends_on "python-setuptools" => :build
  depends_on "python@3.15"

  deny_network_access!

  def install
    venv = virtualenv_create(libexec, "python3.15")
    venv.pip_install_and_link buildpath, build_isolation: false
    generate_completions_from_executable(bin/"mcptoon", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mcptoon --version")

    system bin/"mcptoon", "--dir", testpath/"config", "add", "homebrew-test", "--stdio", "/usr/bin/false"
    assert_match "homebrew-test", shell_output("#{bin}/mcptoon --dir #{testpath}/config list")
    system bin/"mcptoon", "--dir", testpath/"config", "remove", "homebrew-test"
    refute_match "homebrew-test", shell_output("#{bin}/mcptoon --dir #{testpath}/config list")
  end
end
