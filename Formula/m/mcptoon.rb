class Mcptoon < Formula
  include Language::Python::Virtualenv

  desc "Token-efficient MCP client and tool gateway"
  homepage "https://github.com/activeing123/mcptoon"
  url "https://files.pythonhosted.org/packages/62/58/d8f954fd24488da7f8be844ffffecbbffd91e2a2a34c62e9bae24be1cf82/mcptoon-0.8.61.tar.gz"
  sha256 "ef9e1b2a91d269d5dafdfc5fabc83eecc9decfa591d8c0e074de94ec8b5f33d0"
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
