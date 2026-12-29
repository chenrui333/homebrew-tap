class Ifstate < Formula
  include Language::Python::Virtualenv

  desc "Manage host interface settings in a declarative manner"
  homepage "https://ifstate.net"
  url "https://codeberg.org/routerkit/ifstate/archive/2.5.5.tar.gz"
  sha256 "53e24d42ef272e1dd7b2229f8d3a7c7b9ee8e1e4db59d8b8fd617503011d6720"
  license "GPL-3.0-or-later"
  head "https://codeberg.org/routerkit/ifstate.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "77552377b5467f8045bb5e0320c7f4ef0f76e3aac30f1e19790ed89b9ad46f11"
    sha256 cellar: :any, arm64_linux:  "b14ee9b4665a6816db0b362ef202e695b1afa32736755ccf003fb4f9c95ad1de"
    sha256 cellar: :any, x86_64_linux: "d15e27c1166f00e5a7e31985e14ef213eaecc6ec5c136dc02027a76e5c789916"
  end

  depends_on "maturin" => :build # for uv-build
  depends_on "rust" => :build
  depends_on "libyaml"
  depends_on :linux
  depends_on "python@3.14"
  depends_on "rpds-py" => :no_linkage

  pypi_packages exclude_packages: "rpds-py",
                extra_packages:   %w[
                  calver cython flit-core hatch-fancy-pypi-readme hatch-vcs hatchling packaging pathspec pluggy
                  poetry-core setuptools setuptools-scm tomlkit trove-classifiers uv-build vcs-versioning wheel
                ]

  resource "attrs" do
    url "https://files.pythonhosted.org/packages/9a/8e/82a0fe20a541c03148528be8cac2408564a6c9a0cc7e9171802bc1d26985/attrs-26.1.0.tar.gz"
    sha256 "d03ceb89cb322a8fd706d4fb91940737b6642aa36998fe130a9bc96c985eff32"
  end

  resource "calver" do
    url "https://files.pythonhosted.org/packages/4a/96/0c57e3e228ffc54074867406b659b197678674f1f0bf600d114965289834/calver-2025.10.20.tar.gz"
    sha256 "c98b376c2424642224d456b2f70c51402343e008c63d204634665e1a2a2835f5"
  end

  resource "cython" do
    url "https://files.pythonhosted.org/packages/98/de/dff7f5fcfd06a947b16bbd66568e3e8f291cd9a17c35fd04b43b5a7ad3bf/cython-3.3.2.tar.gz"
    sha256 "e789d9fd939b74fb8c572fc2b689e3b14bd141ba95243693a546064c8179a1d3"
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

  resource "jsonschema" do
    url "https://files.pythonhosted.org/packages/b3/fc/e067678238fa451312d4c62bf6e6cf5ec56375422aee02f9cb5f909b3047/jsonschema-4.26.0.tar.gz"
    sha256 "0c26707e2efad8aa1bfc5b7ce170f3fccc2e4918ff85989ba9ffa9facb2be326"
  end

  resource "jsonschema-specifications" do
    url "https://files.pythonhosted.org/packages/19/74/a633ee74eb36c44aa6d1095e7cc5569bebf04342ee146178e2d36600708b/jsonschema_specifications-2025.9.1.tar.gz"
    sha256 "b540987f239e745613c7a9176f3edb72b832a4ac465cf02712288397832b5e8d"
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

  resource "pyroute2" do
    url "https://files.pythonhosted.org/packages/ea/c4/b0371b2f08a8ce1275e3118486658c6dabd59292ddb5f6a8594ed1e18881/pyroute2-0.9.8.tar.gz"
    sha256 "ceaf4a5920a9fa8052195a714013c5920ba7644c43c99c5be665891837c8ce2c"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
    sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
  end

  resource "referencing" do
    url "https://files.pythonhosted.org/packages/22/f5/df4e9027acead3ecc63e50fe1e36aca1523e1719559c499951bb4b53188f/referencing-0.37.0.tar.gz"
    sha256 "44aefc3142c5b842538163acb373e24cce6632bd54bdb01b21ad5863489f50d8"
  end

  resource "setproctitle" do
    url "https://files.pythonhosted.org/packages/49/b0/6b8a516c5a9e9630bd5293db78314ac012f690305fe93beadea388626efb/setproctitle-1.3.8.tar.gz"
    sha256 "cafe209d064a6efb88cb45a03e97981ff8832802b2b5d009dde0197a3b7b41c8"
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

  resource "uv-build" do
    url "https://files.pythonhosted.org/packages/d5/11/0b7578c100f50d0879c76695d8a5df481f74cb46b11862bfed564c49c8ec/uv_build-0.14.0.tar.gz"
    sha256 "7dde1268624cdb440aee5c56b601527db31c85eb5b8fd58de68fa80d75121c61"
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

  def fetch
    resource("uv-build").stage do
      # Maturin reads Cargo metadata for every target, not just the build host.
      system "cargo", "fetch", "--locked"
    end
  end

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
      uv-build
      vcs-versioning
      setuptools-scm
      pluggy
      hatchling
      hatch-fancy-pypi-readme
      hatch-vcs
      wheel
    ]

    ENV.append_path "PYTHONPATH", formula_opt_prefix("maturin")/Language::Python.site_packages("python3.14")
    ENV.prepend_path "PATH", libexec/"bin"
    ENV["CARGO_NET_OFFLINE"] = "true"
    # Cython is only a build tool for the pyyaml extension; skip compiling Cython itself.
    ENV["NO_CYTHON_COMPILE"] = "true"
    ENV["PYYAML_FORCE_LIBYAML"] = "1"

    venv = virtualenv_create(libexec, "python3.14")
    build_resources.each do |name|
      venv.pip_install resource(name), build_isolation: false
    end
    venv.pip_install resources.reject { |r| build_resources.include?(r.name) }, build_isolation: false
    venv.pip_install_and_link buildpath, build_isolation: false
  end

  test do
    # Even --version imports netlink backends, and validate opens them before checking the schema.
    # Exercise the installed schema and native dependencies without importing libifstate.
    (testpath/"ifstate.yaml").write "interfaces: {}\n"
    (testpath/"invalid.yaml").write "interfaces: {}\nbogus: true\n"
    (testpath/"malformed.yaml").write "interfaces: [\n"
    (testpath/"test.py").write <<~PYTHON
      import importlib.machinery
      import importlib.metadata
      import json
      import sys
      from pathlib import Path

      import jsonschema
      import rpds.rpds
      import yaml
      import yaml._yaml

      assert sys.version_info[:2] == (3, 14)
      distribution = importlib.metadata.distribution("ifstate")
      assert distribution.version == "#{version}"
      assert yaml.__with_libyaml__
      for module in (yaml._yaml, rpds.rpds):
          assert any(module.__file__.endswith(suffix) for suffix in importlib.machinery.EXTENSION_SUFFIXES)
      assert Path(rpds.rpds.__file__).resolve().is_relative_to(Path("#{formula_opt_prefix("rpds-py")}").resolve())
      original = rpds.HashTrieMap({"interfaces": {}})
      changed = original.insert("bogus", True)
      assert "bogus" not in original and changed["bogus"] is True

      schema_path = distribution.locate_file("libifstate/schema/2/ifstate.conf.schema.json")
      schema = json.loads(schema_path.read_text())
      validator_type = jsonschema.validators.validator_for(schema)
      validator_type.check_schema(schema)
      validator = validator_type(schema, format_checker=jsonschema.FormatChecker())
      with open("ifstate.yaml") as stream:
          validator.validate(yaml.load(stream, Loader=yaml.CSafeLoader))
      with open("invalid.yaml") as stream:
          errors = list(validator.iter_errors(yaml.load(stream, Loader=yaml.CSafeLoader)))
      assert any(error.validator == "additionalProperties" and "bogus" in error.instance for error in errors)
      try:
          with open("malformed.yaml") as stream:
              yaml.load(stream, Loader=yaml.CSafeLoader)
      except yaml.YAMLError:
          pass
      else:
          raise AssertionError("Malformed YAML was accepted")
    PYTHON
    system libexec/"bin/python", "test.py"
    system "python3.14", "-m", "pip", "--python", libexec/"bin/python", "check"
  end
end
