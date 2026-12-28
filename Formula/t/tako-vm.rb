class TakoVm < Formula
  include Language::Python::Virtualenv

  desc "Secure Python code execution in isolated Docker containers"
  homepage "https://github.com/Tako-Research/TakoVM"
  url "https://github.com/Tako-Research/TakoVM/archive/refs/tags/v0.3.1.tar.gz"
  sha256 "426646ae80c0693847513538bf66fe457503ee760ce12b0c9d1f52cda9a506f3"
  license "Apache-2.0"
  head "https://github.com/Tako-Research/TakoVM.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ff66ce3d37d02af7dd8b337414fc9bf23bd2592c657e3052b872375510b657f0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "216ba1f8675a4f39e6764b423c67df6c45ffd991ea7da848cd1e4451a3211c17"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6109f8f3683e15a31b59f0828ece6dfefafa8390fadcca6df42f6e9aa4da6728"
    sha256 cellar: :any,                 arm64_linux:   "e040f629c0ea5b9b63c89ed8b4016a67b722fcbc329e00413bbcc74b94159881"
    sha256 cellar: :any,                 x86_64_linux:  "058a00ceea2349bdbcc19106209b511f61b7ccc81a15a99cbcbd314127e82782"
  end

  depends_on "certifi" => :no_linkage
  depends_on "libpq"
  depends_on "libyaml"
  depends_on "pydantic" => :no_linkage
  depends_on "python@3.14"

  # psycopg-binary only has wheels; psycopg loads the libpq formula instead.
  pypi_packages exclude_packages: %w[certifi psycopg-binary pydantic],
                extra_packages:   %w[
                  calver cython flit-core hatch-vcs hatchling packaging pathspec pluggy poetry-core setuptools
                  setuptools-scm tomlkit trove-classifiers vcs-versioning wheel
                ]

  resource "calver" do
    url "https://files.pythonhosted.org/packages/4a/96/0c57e3e228ffc54074867406b659b197678674f1f0bf600d114965289834/calver-2025.10.20.tar.gz"
    sha256 "c98b376c2424642224d456b2f70c51402343e008c63d204634665e1a2a2835f5"
  end

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"
  end

  resource "cython" do
    url "https://files.pythonhosted.org/packages/98/de/dff7f5fcfd06a947b16bbd66568e3e8f291cd9a17c35fd04b43b5a7ad3bf/cython-3.3.2.tar.gz"
    sha256 "e789d9fd939b74fb8c572fc2b689e3b14bd141ba95243693a546064c8179a1d3"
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

  resource "idna" do
    url "https://files.pythonhosted.org/packages/f4/93/83426e4c44739bb1a111a50d9bbb4a6153da9626b0a662a5abf646d95a02/idna-3.22.tar.gz"
    sha256 "136575f565152762663bf6bd8c7f11b78fc2e31c9b7bc2305c5a7bc61b7788ed"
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

  resource "psycopg" do
    url "https://files.pythonhosted.org/packages/dd/4d/f5955b4ab84f3625b65c54748def895646da82b5c98a89c59680401245c0/psycopg-3.3.11.tar.gz"
    sha256 "4def5804265c295cf4ceb25687864f9e1dcb10960d2aa3696f00976e8c4583c4"
  end

  resource "psycopg-pool" do
    url "https://files.pythonhosted.org/packages/ec/f4/bc762708d6dafd1038b15bd4c933cfa4ed9074af3fae9c79991db4858856/psycopg_pool-3.3.4.tar.gz"
    sha256 "ef1db57fb80c10f7a9bd378fc076a528daf16c1bc6175ca2dedf938ccf05b01f"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
    sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
  end

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"
  end

  resource "setuptools" do
    url "https://files.pythonhosted.org/packages/70/b3/c19426f783614d625699a4b247faf628ea9ab1db228674491767b417f9e1/setuptools-84.2.1.tar.gz"
    sha256 "3ff8b3b5492a0aa66960f4419365a86b84e013070d4313e4d4a6894f5d64d6bc"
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

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/d4/a4/bbf89623456fed491a6620fb1983795ae40d3bdd29baa3816895f4047240/urllib3-2.8.1.tar.gz"
    sha256 "e7d3300530d62cdca7358781619e2d9ec169098e948ec0a2c5bef45b652f6b95"
  end

  resource "vcs-versioning" do
    url "https://files.pythonhosted.org/packages/ad/e7/2a691db7d076b75d099fdba1a14cd966931f2aeb591e77f6d22f15097326/vcs_versioning-2.6.0.tar.gz"
    sha256 "22e9159288e2d8bca2fa6f6c31c34c9c66aec157f60e9e526f5d160d2516d60f"
  end

  resource "wheel" do
    url "https://files.pythonhosted.org/packages/d0/20/50ed6bdf27dec98b568a8ae25dc599f35baa3d9709f9e83fd1edb56b9a90/wheel-0.48.0.tar.gz"
    sha256 "94800765601e9171bf5d58d066e640662842bcedcbab982b2c90787a2c987322"
  end

  deny_network_access!

  def install
    build_resources = %w[
      flit-core
      packaging
      pathspec
      poetry-core
      setuptools
      calver
      cython
      tomlkit
      trove-classifiers
      vcs-versioning
      setuptools-scm
      pluggy
      hatchling
      hatch-vcs
      wheel
    ]

    # PyYAML imports Cython in the build interpreter; use its source resource without compiling Cython itself.
    ENV["NO_CYTHON_COMPILE"] = "true"

    venv = virtualenv_create(libexec, "python3.14")
    build_resources.each do |name|
      venv.pip_install resource(name), build_isolation: false
    end
    venv.pip_install resources.reject { |r| build_resources.include?(r.name) }, build_isolation: false
    venv.pip_install_and_link buildpath, build_isolation: false
  end

  def caveats
    <<~EOS
      tako-vm requires Docker to be installed and running for code execution.
      Install Docker Desktop or Docker Engine before using this tool.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tako-vm version")

    (testpath/"tako_vm.yaml").write <<~YAML
      data_dir: #{testpath}/data
      max_workers: 2
      log_level: debug
      job_types:
        - name: homebrew
          timeout: 45
          memory_limit: 256m
    YAML
    assert_match "Configuration is valid!", shell_output("#{bin}/tako-vm validate tako_vm.yaml")

    config = JSON.parse(shell_output("#{bin}/tako-vm --config tako_vm.yaml config --json"))
    assert_equal "DEBUG", config.fetch("log_level")

    (testpath/"invalid.yaml").write "default_timeout: 301\nmax_timeout: 300\n"
    output = shell_output("#{bin}/tako-vm validate invalid.yaml 2>&1", 1)
    assert_match "Validation FAILED", output
    assert_match "default_timeout must be <= max_timeout", output
    system formula_opt_bin("python@3.14")/"python3.14", "-m", "pip",
           "--python", libexec/"bin/python", "check"
  end
end
