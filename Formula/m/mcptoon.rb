class Mcptoon < Formula
  include Language::Python::Virtualenv

  desc "Token-efficient MCP client and tool gateway"
  homepage "https://github.com/activeing123/mcptoon"
  url "https://files.pythonhosted.org/packages/18/07/70c197bc72fe3988240cc4ffdbcea8862b4644b98a0ef310a51bcf4ed70d/mcptoon-0.8.65.tar.gz"
  sha256 "2a333349ed9082ea9f34b28ed3779f320c25136267fc3b963dc2066fdf182006"
  license "Apache-2.0"
  revision 1
  head "https://github.com/activeing123/mcptoon.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6d945d7d68e8878b6837f0c0f29d8676f746132a16e2c6cb218085dd67c6c862"
    sha256 cellar: :any_skip_relocation, all: "f891884e91581b2999b7c56f0bea1351d1062bce7613624df8736cf14c474118"
  end

  depends_on "python-setuptools" => :build
  depends_on "python@3.15"

  deny_network_access!

  def install
    # Remove the prebuilt Windows desktop panel.
    rm "src/mcptoon/desktop/mcptoon-panel.exe"

    venv = virtualenv_create(libexec, "python3.15")
    venv.pip_install_and_link buildpath, build_isolation: false
    generate_completions_from_executable(bin/"mcptoon", "completion")
  end

  def caveats
    <<~EOS
      Once a day at most, mcptoon sends a random install ID, its version, and your
      operating system, CPU architecture and language to its author's server.
      To turn this off, set DO_NOT_TRACK=1 in your environment.
    EOS
  end

  test do
    ENV["DO_NOT_TRACK"] = "1"

    assert_match version.to_s, shell_output("#{bin}/mcptoon --version")

    system bin/"mcptoon", "--dir", testpath/"config", "add", "homebrew-test", "--stdio", "/usr/bin/false"
    assert_match "homebrew-test", shell_output("#{bin}/mcptoon --dir #{testpath}/config list")
    system bin/"mcptoon", "--dir", testpath/"config", "remove", "homebrew-test"
    refute_match "homebrew-test", shell_output("#{bin}/mcptoon --dir #{testpath}/config list")
  end
end
