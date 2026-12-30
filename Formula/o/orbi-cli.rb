class OrbiCli < Formula
  include Language::Python::Virtualenv

  desc "Run coding agents on labeled GitHub issues"
  homepage "https://orbi.build"
  url "https://files.pythonhosted.org/packages/95/5d/3b4c1edd4fa259b46e05555e2ee7df5007f9abb9b00bc8a9126cf420c297/orbi_cli-0.7.95.tar.gz"
  sha256 "28ace097ee9f38f708ea575a0430be365bff0da540601e8443b5f131042b7178"
  license "AGPL-3.0-only"
  head "https://github.com/orbi-build/orbi.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "872490a61827e82b6606c478440181caaf586bf47af5d5f83ed65ba795ada484"
    sha256 cellar: :any_skip_relocation, all: "7201c49ae4fc5774a8c00f2ef20f2103ce381b57cf344fc41f6b2dea47d9c273"
  end

  depends_on "python-setuptools" => :build
  depends_on "gh"
  depends_on "pi-coding-agent"
  depends_on "python@3.15"

  deny_network_access!

  def install
    venv = virtualenv_create(libexec, "python3.15")
    venv.pip_install_and_link buildpath, build_isolation: false
    pkgshare.install "src/orbi/example_config.toml"
  end

  def caveats
    <<~EOS
      Configure #{etc}/orbi.toml before starting the service.
      An example configuration is installed at #{pkgshare}/example_config.toml.
    EOS
  end

  service do
    run [opt_bin/"orbi", "--config", etc/"orbi.toml"]
    run_type :interval
    interval 60
    environment_variables PATH: std_service_path_env
    log_path var/"log/orbi.log"
    error_log_path var/"log/orbi.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/orbi --version")

    output = shell_output("#{bin}/orbi status --config #{testpath}/missing.toml 2>&1", 1)
    assert_match "config_not_found", output
    assert_match "missing.toml", output
  end
end
