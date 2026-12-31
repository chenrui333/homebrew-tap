class AutotoolsLanguageServer < Formula
  include Language::Python::Virtualenv

  desc "Language tools for Autotools, support configure.ac, Makefile.am, Makefile"
  homepage "https://github.com/Freed-Wu/autotools-language-server"
  url "https://files.pythonhosted.org/packages/0b/28/b1f1c2d5e2f85559489f604ea8adb42bf21aae9b50f8c3c20b678646d0d8/autotools_language_server-0.1.4.tar.gz"
  sha256 "048b793c2f2f3aabee4175a66b3baff7012238b6bbfedfa9e8878a54a11a2b37"
  license "GPL-3.0-or-later"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "01869c0434c0d30265018da1c2b8cf1b74abf35bab434d591c99776cab0c58ee"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6456152a726f5fe1b953c529e739931c03908b4b4faaee526919881803bcc389"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "83fa82c86ac0ea09c48fa094d6a78eb4a837067bb9c4efc6ed06f4a9552ada3c"
    sha256 cellar: :any,                 arm64_linux:   "e738da8f0478d16ed47eb2d18b099e0ac040cda6ad40f3583a2d757a5fb5f558"
    sha256 cellar: :any,                 x86_64_linux:  "5d374fcf08c77150f181f364ee350357692db57a36048446d630b2fb38ed61ef"
  end

  depends_on "python@3.14"
  depends_on "rpds-py" => :no_linkage

  # jq rejects newer releases of cython.
  pypi_packages extra_packages:   %w[
                  cython==3.2.3 flit-core hatch-fancy-pypi-readme hatch-vcs hatchling packaging pathspec
                  pluggy poetry-core setuptools setuptools-scm trove-classifiers vcs-versioning
                ],
                exclude_packages: "rpds-py"

  resource "attrs" do
    url "https://files.pythonhosted.org/packages/9a/8e/82a0fe20a541c03148528be8cac2408564a6c9a0cc7e9171802bc1d26985/attrs-26.1.0.tar.gz"
    sha256 "d03ceb89cb322a8fd706d4fb91940737b6642aa36998fe130a9bc96c985eff32"
  end

  resource "cattrs" do
    url "https://files.pythonhosted.org/packages/23/75/e72b839c3dc869c990b4842f3dba730bdcdf5215f68fc7955edf849a1792/cattrs-26.2.1.tar.gz"
    sha256 "679132bfdc225c5ee40c024fc42519954767c387f950dc6751946c586bccdc6d"
  end

  resource "cython" do
    url "https://files.pythonhosted.org/packages/39/e1/c0d92b1258722e1bc62a12e630c33f1f842fdab53fd8cd5de2f75c6449a9/cython-3.2.3.tar.gz"
    sha256 "f13832412d633376ffc08d751cc18ed0d7d00a398a4065e2871db505258748a6"
  end

  resource "flit-core" do
    url "https://files.pythonhosted.org/packages/d3/8b/0370578a456986d6995344967a479dd5c9d4e064681550c2a9594bb58b4a/flit_core-4.2.0.tar.gz"
    sha256 "84e4e4d8fdd45ba2613800a3ebc6834de26d47ec9746efc3719f94181137b460"
  end

  resource "hatch-fancy-pypi-readme" do
    url "https://files.pythonhosted.org/packages/f3/0f/aed57c301f339936eb91cb4d8c1e5088a101081854bd3ec18a889df32365/hatch_fancy_pypi_readme-25.1.0.tar.gz"
    sha256 "9c58ed3dff90d51f43414ce37009ad1d5b0f08ffc9fc216998a06380f01c0045"
  end

  resource "hatch-vcs" do
    url "https://files.pythonhosted.org/packages/6b/b0/4cc743d38adbee9d57d786fa496ed1daadb17e48589b6da8fa55717a0746/hatch_vcs-0.5.0.tar.gz"
    sha256 "0395fa126940340215090c344a2bf4e2a77bcbe7daab16f41b37b98c95809ff9"
  end

  resource "hatchling" do
    url "https://files.pythonhosted.org/packages/7a/f1/e47b937226ae3b093bbd0132eb0b7ee5bfad12c2b5324afd10ae49946b05/hatchling-1.33.0.tar.gz"
    sha256 "4c422bd4d554fcff5de5b73e9596f85e41e9f97f7e553d8f7595ecb31a627bef"
  end

  resource "jq" do
    url "https://files.pythonhosted.org/packages/67/67/bd53dc762c2e7728b7b32bdbe59ecb74ae6bc6b7609e5063e6e44553b44f/jq-1.13.0.tar.gz"
    sha256 "e62bdddeab3b8a0a404581a7bb6f1e8c4cc6082280870031f746074f4cac52c0"
  end

  resource "jsonschema" do
    url "https://files.pythonhosted.org/packages/b3/fc/e067678238fa451312d4c62bf6e6cf5ec56375422aee02f9cb5f909b3047/jsonschema-4.26.0.tar.gz"
    sha256 "0c26707e2efad8aa1bfc5b7ce170f3fccc2e4918ff85989ba9ffa9facb2be326"
  end

  resource "jsonschema-specifications" do
    url "https://files.pythonhosted.org/packages/19/74/a633ee74eb36c44aa6d1095e7cc5569bebf04342ee146178e2d36600708b/jsonschema_specifications-2025.9.1.tar.gz"
    sha256 "b540987f239e745613c7a9176f3edb72b832a4ac465cf02712288397832b5e8d"
  end

  resource "lsp-tree-sitter" do
    url "https://files.pythonhosted.org/packages/0d/82/45482d06f12238f749b5f0e816826d8d70d199368d3ec8453016e3712912/lsp_tree_sitter-0.2.21.tar.gz"
    sha256 "e4e737be39bf7abcc0e870a100294d0ace40be81ee5b8d27005b1d0c9936ae93"
  end

  resource "lsprotocol" do
    url "https://files.pythonhosted.org/packages/e9/26/67b84e6ec1402f0e6764ef3d2a0aaf9a79522cc1d37738f4e5bb0b21521a/lsprotocol-2025.0.0.tar.gz"
    sha256 "e879da2b9301e82cfc3e60d805630487ac2f7ab17492f4f5ba5aaba94fe56c29"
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

  resource "pygls" do
    url "https://files.pythonhosted.org/packages/51/04/6d5571a4963ae8ec2adc958445c40c463c7863fb49ac7af7065729581b9e/pygls-3.0.0.tar.gz"
    sha256 "dc13873fda9b194120d5b0cb30491fdf77b2ff2b59632fd7f17b04b8814dbbd4"
  end

  resource "referencing" do
    url "https://files.pythonhosted.org/packages/22/f5/df4e9027acead3ecc63e50fe1e36aca1523e1719559c499951bb4b53188f/referencing-0.37.0.tar.gz"
    sha256 "44aefc3142c5b842538163acb373e24cce6632bd54bdb01b21ad5863489f50d8"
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

  resource "tree-sitter" do
    url "https://files.pythonhosted.org/packages/6f/ed/07c594be37b6fd8d4b43b1deb7acc03008a613bf0fa6e3e8576ebb5639fe/tree_sitter-0.27.0.tar.gz"
    sha256 "5ac47f29033af9c01b034f79f0234cde40d73a36976bce05256b3dbf05a2db4b"
  end

  resource "tree-sitter-autoconf" do
    url "https://files.pythonhosted.org/packages/35/2c/56cf88c33c18ef3e73fda2358723f14529eae6dcc7be484f5d6e12731fa6/tree_sitter_autoconf-0.0.4.tar.gz"
    sha256 "3cbf941b7673981ace4ae1d5b6800a33afa69b3419884a157968a8b211c88416"
  end

  resource "trove-classifiers" do
    url "https://files.pythonhosted.org/packages/bf/93/af436dfaa845cab5d96f0adbc1e4f3730532d37fa249e4eb796fb1d7fc82/trove_classifiers-2026.9.21.13.tar.gz"
    sha256 "0a9ebc8d4e2f3e8a22848c5258033035bec17a3012ac3fea16dbaa764489eb71"
  end

  resource "typing-extensions" do
    url "https://files.pythonhosted.org/packages/f6/cc/6253133b5bb138fc3306cebfbda2c520f545d36b5be2c7255cc528bb45d6/typing_extensions-4.16.0.tar.gz"
    sha256 "dc983d19a509c94dba722ee6abd33940f7c05a89e243c47e907eb4db6f1a43e5"
  end

  resource "vcs-versioning" do
    url "https://files.pythonhosted.org/packages/ad/e7/2a691db7d076b75d099fdba1a14cd966931f2aeb591e77f6d22f15097326/vcs_versioning-2.6.0.tar.gz"
    sha256 "22e9159288e2d8bca2fa6f6c31c34c9c66aec157f60e9e526f5d160d2516d60f"
  end

  deny_network_access!

  def install
    build_resources = %w[
      setuptools
      flit-core
      poetry-core
      packaging
      pathspec
      trove-classifiers
      vcs-versioning
      setuptools-scm
      pluggy
      cython
      tomlkit
      hatchling
      hatch-vcs
      hatch-fancy-pypi-readme
    ]

    # Cython is only needed at build time; skip compiling Cython itself
    ENV["NO_CYTHON_COMPILE"] = "true"

    venv = virtualenv_create(libexec, "python3.14")
    build_resources.each do |name|
      venv.pip_install resource(name), build_isolation: false
    end
    resources.reject { |resource| build_resources.include?(resource.name) }.each do |resource|
      resource.stage do
        if resource.name == "lsp-tree-sitter"
          inreplace "pyproject.toml", 'requires = ["uv_build"]', 'requires = ["setuptools"]'
          inreplace "pyproject.toml", 'build-backend = "uv_build"', 'build-backend = "setuptools.build_meta"'
        end
        venv.pip_install Pathname.pwd, build_isolation: false
      end
    end

    inreplace "pyproject.toml", 'requires = ["uv_build"]', 'requires = ["setuptools"]'
    inreplace "pyproject.toml", 'build-backend = "uv_build"', 'build-backend = "setuptools.build_meta"'
    venv.pip_install_and_link buildpath, build_isolation: false
    (venv.site_packages/"autotools_language_server").install "src/autotools_language_server/assets"
  end

  test do
    json = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"processId":null,"rootUri":null,"capabilities":{}}}
    JSON
    input = "Content-Length: #{json.bytesize}\r\n\r\n#{json}"
    output = pipe_output((bin/"autotools-language-server").to_s, input, 0)

    assert_match version.to_s, output
    assert_match "completionProvider", output
  end
end
