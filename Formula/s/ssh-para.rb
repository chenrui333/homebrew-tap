class SshPara < Formula
  include Language::Python::Virtualenv

  desc "Interactive parallel SSH jobs manager"
  homepage "https://joknarf.github.io/joknarf-tools/"
  url "https://github.com/joknarf/ssh-para/archive/refs/tags/1.7.53.tar.gz"
  sha256 "81e4b2839b40b2ca297bb4f92fccb570f7e1aef78d2ebf32e232bdce65096d67"
  license "MIT"
  head "https://github.com/joknarf/ssh-para.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f14cb836389ae5a2ee049cf715045d6a2a2f60565ab9636f4c3874ab21b80452"
    sha256 cellar: :any_skip_relocation, all: "a34c7ad06aee7d5e8eff6eb5236f6845dc97d78538b8ba1d1dbae8d30b62f531"
  end

  depends_on "python-setuptools" => :build
  depends_on "python@3.15"

  on_linux do
    depends_on "openssh"
  end

  pypi_packages package_name:     "ssh-para",
                exclude_packages: "setuptools",
                extra_packages:   %w[
                  calver flit-core hatch-vcs hatchling packaging pathspec pluggy poetry-core setuptools-scm
                  tomlkit trove-classifiers vcs-versioning
                ]

  resource "argcomplete" do
    url "https://files.pythonhosted.org/packages/81/49/ed5eda857def796df933e7f09e44af15f585408f5baa80fe0415197ff751/argcomplete-3.9.3.tar.gz"
    sha256 "4a5c5e3fa695b75c0d8691c9240d9720c076f22590009f34f3ee5695f8bef138"
  end

  resource "calver" do
    url "https://files.pythonhosted.org/packages/4a/96/0c57e3e228ffc54074867406b659b197678674f1f0bf600d114965289834/calver-2025.10.20.tar.gz"
    sha256 "c98b376c2424642224d456b2f70c51402343e008c63d204634665e1a2a2835f5"
  end

  resource "colorama" do
    url "https://files.pythonhosted.org/packages/d8/53/6f443c9a4a8358a93a6792e2acffb9d9d5cb0a5cfd8802644b7b1c9a02e4/colorama-0.4.6.tar.gz"
    sha256 "08695f5cb7ed6e0531a20572697297273c47b8cae5a63ffc6d6ed5c201be6e44"
  end

  resource "flit-core" do
    url "https://files.pythonhosted.org/packages/d3/8b/0370578a456986d6995344967a479dd5c9d4e064681550c2a9594bb58b4a/flit_core-4.2.0.tar.gz"
    sha256 "84e4e4d8fdd45ba2613800a3ebc6834de26d47ec9746efc3719f94181137b460"
  end

  resource "hatch-vcs" do
    url "https://files.pythonhosted.org/packages/6b/b0/4cc743d38adbee9d57d786fa496ed1daadb17e48589b6da8fa55717a0746/hatch_vcs-0.5.0.tar.gz"
    sha256 "0395fa126940340215090c344a2bf4e2a77bcbe7daab16f41b37b98c95809ff9"
  end

  resource "hatchling" do
    url "https://files.pythonhosted.org/packages/7a/f1/e47b937226ae3b093bbd0132eb0b7ee5bfad12c2b5324afd10ae49946b05/hatchling-1.33.0.tar.gz"
    sha256 "4c422bd4d554fcff5de5b73e9596f85e41e9f97f7e553d8f7595ecb31a627bef"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "pathspec" do
    url "https://files.pythonhosted.org/packages/5a/82/42f767fc1c1143d6fd36efb827202a2d997a375e160a71eb2888a925aac1/pathspec-1.1.1.tar.gz"
    sha256 "17db5ecd524104a120e173814c90367a96a98d07c45b2e10c2f3919fff91bf5a"
  end

  resource "pluggy" do
    url "https://files.pythonhosted.org/packages/bf/db/7fc19e6f2dc92a966727031389fc2e08b558f0f25eb7403c1119ad4713cd/pluggy-1.7.0.tar.gz"
    sha256 "d1eaa46ebb595891b860ab086b4d09c8588af65ebd4361b8e8f4bb8920b90ba8"
  end

  resource "poetry-core" do
    url "https://files.pythonhosted.org/packages/42/b5/50f1fda26c4fe5b1d6ce5cdf0391bdfa1ca12fdcb8ad68344d5cf678fc90/poetry_core-2.5.0.tar.gz"
    sha256 "81d04c9253b19d0604718268d781867c8f7b2128e5b25bbf1e84141eec6b89c4"
  end

  resource "setuptools-scm" do
    url "https://files.pythonhosted.org/packages/85/d8/fc143f88819ccf10ba2388ba86732ee2de193e578234e25a783f6cc14bf7/setuptools_scm-10.3.4.tar.gz"
    sha256 "a69f28bfc245608781205e912faae437c2b2165773afa4e7b979d77447a69dd2"
  end

  resource "tomlkit" do
    url "https://files.pythonhosted.org/packages/c9/85/4a7c68111c057a6498f5bc721ef93b388b420bb31d7020759f18a5f0c2ec/tomlkit-0.15.3.tar.gz"
    sha256 "b3c3020ec1a4bd469d12e31fb4da938e7f6ba758cdbec3fd9047db63120eaf81"
  end

  resource "trove-classifiers" do
    url "https://files.pythonhosted.org/packages/bf/93/af436dfaa845cab5d96f0adbc1e4f3730532d37fa249e4eb796fb1d7fc82/trove_classifiers-2026.9.21.13.tar.gz"
    sha256 "0a9ebc8d4e2f3e8a22848c5258033035bec17a3012ac3fea16dbaa764489eb71"
  end

  resource "vcs-versioning" do
    url "https://files.pythonhosted.org/packages/ad/e7/2a691db7d076b75d099fdba1a14cd966931f2aeb591e77f6d22f15097326/vcs_versioning-2.6.0.tar.gz"
    sha256 "22e9159288e2d8bca2fa6f6c31c34c9c66aec157f60e9e526f5d160d2516d60f"
  end

  deny_network_access!

  def install
    build_resources = %w[
      calver flit-core packaging pathspec poetry-core tomlkit trove-classifiers vcs-versioning setuptools-scm
      pluggy hatchling hatch-vcs
    ]

    ENV["SETUPTOOLS_SCM_PRETEND_VERSION_FOR_SSH_PARA"] = version.to_s if build.stable?

    venv = virtualenv_create(libexec, "python3.15")
    build_resources.each do |name|
      venv.pip_install resource(name), build_isolation: false
    end
    venv.pip_install resources.reject { |r| build_resources.include?(r.name) }, build_isolation: false
    venv.pip_install_and_link buildpath, build_isolation: false

    generate_completions_from_executable(bin/"ssh-para", "--completion", shells: [:bash, :zsh])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ssh-para --version")

    (testpath/"bin/ssh").write <<~SH
      #!/bin/sh
      echo "connected to $1"
    SH
    chmod 0755, testpath/"bin/ssh"
    ENV.prepend_path "PATH", testpath/"bin"

    output = shell_output("#{bin}/ssh-para --dirlog logs --hosts web1 db1 -- uptime 2>&1")
    assert_match "2/2 jobs run", output
    assert_match "success: 2 - failed: 0", output
    assert_match "db1: connected to db1", shell_output("#{bin}/ssh-para --dirlog logs --logs '*.out'")
  end
end
