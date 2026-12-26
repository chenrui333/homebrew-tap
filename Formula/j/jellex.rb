class Jellex < Formula
  include Language::Python::Virtualenv

  desc "TUI to filter JSON and JSON Lines data with Python syntax"
  homepage "https://github.com/kellyjonbrazil/jellex"
  url "https://github.com/kellyjonbrazil/jellex/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "e6dd329205647d7c0d6305af5ff610a9cbbd7af860e00e7b5c3001d92396d025"
  license "MIT"
  head "https://github.com/kellyjonbrazil/jellex.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "cb97cad152e87ded119934eb110a89bf5ece63d912f1fa709432a477ad71b857"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1ae937b372eeec99db499fa6a2d90731809e37a18503d9f4eb3be3931e723a30"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "76f9507a4128b087f9754dbb58ec0267518c4ad659fe906c1c7bf2c2b43c8087"
    sha256 cellar: :any,                 arm64_linux:   "27edb3dbeabc5767d276a969bff6e5cf824c52ab03b1e024fe2f566ad656b718"
    sha256 cellar: :any,                 x86_64_linux:  "6908df7056ab1f089564c4aed9c1c6bb057828f82ec9fa189320f9ba5977673c"
  end

  depends_on "python-setuptools" => :build
  depends_on "python@3.15"

  pypi_packages exclude_packages: "setuptools",
                extra_packages:   %w[
                  calver flit-core hatchling packaging pathspec pluggy poetry-core setuptools-scm tomlkit
                  trove-classifiers vcs-versioning
                ]

  resource "calver" do
    url "https://files.pythonhosted.org/packages/4a/96/0c57e3e228ffc54074867406b659b197678674f1f0bf600d114965289834/calver-2025.10.20.tar.gz"
    sha256 "c98b376c2424642224d456b2f70c51402343e008c63d204634665e1a2a2835f5"
  end

  resource "flit-core" do
    url "https://files.pythonhosted.org/packages/d3/8b/0370578a456986d6995344967a479dd5c9d4e064681550c2a9594bb58b4a/flit_core-4.2.0.tar.gz"
    sha256 "84e4e4d8fdd45ba2613800a3ebc6834de26d47ec9746efc3719f94181137b460"
  end

  resource "hatchling" do
    url "https://files.pythonhosted.org/packages/7a/f1/e47b937226ae3b093bbd0132eb0b7ee5bfad12c2b5324afd10ae49946b05/hatchling-1.33.0.tar.gz"
    sha256 "4c422bd4d554fcff5de5b73e9596f85e41e9f97f7e553d8f7595ecb31a627bef"
  end

  resource "jello" do
    url "https://files.pythonhosted.org/packages/be/2a/e4a7db1c795ec7e3f85de817c7dd2cacbaddc907101c7ef523a34510bea9/jello-2.1.0.tar.gz"
    sha256 "62913fa88a5a30029bf5ba518d0734b4fdb58549651e78cff39bb2152a8e010e"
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

  resource "prompt-toolkit" do
    url "https://files.pythonhosted.org/packages/7d/ea/39b988c938f75cb75d7045b5c69f8bfed47ee2152c8837fb403de29d6fb8/prompt_toolkit-3.0.53.tar.gz"
    sha256 "9ec8a0ad96d5c56148b3f914aa79c1564c3fde5d2e6b876e7bc327e353cf8fa6"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/79/ed/5d12f19e8ad5e6a2ba0e1e10cdb1de6ee77a266065dc893645412aeb82bc/pygments-2.21.1.tar.gz"
    sha256 "53c6f74de0141a082ac434e208b3f467b4698804b75b40e5e1570f331b04243d"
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

  resource "wcwidth" do
    url "https://files.pythonhosted.org/packages/26/a7/47de4acf6d05145685a9c8ac9de666af935a1cf491197e8add76d4c4f21d/wcwidth-0.9.6.tar.gz"
    sha256 "17ed780897b9dcc95eb71324425b2bc0500a6f4d4f2461db6ac4fd212daa3f3c"
  end

  deny_network_access!

  def install
    build_resources = %w[
      calver flit-core packaging pathspec poetry-core tomlkit trove-classifiers vcs-versioning setuptools-scm
      pluggy hatchling
    ]

    venv = virtualenv_create(libexec, "python3.15")
    build_resources.each do |name|
      venv.pip_install resource(name), build_isolation: false
    end
    venv.pip_install resources.reject { |r| build_resources.include?(r.name) }, build_isolation: false
    venv.pip_install_and_link buildpath, build_isolation: false
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/jellex --version")

    (testpath/"invalid.txt").write "not json"
    output = shell_output("#{bin}/jellex invalid.txt 2>&1", 1)
    assert_match "That was not a JSON or JSON Lines file", output

    (testpath/"users.json").write '{"users": [{"name": "Ada", "admin": true}, {"name": "Bob", "admin": false}]}'
    (testpath/"query.py").write <<~PYTHON
      from jellex.cli import run_query

      print(run_query("[user.name for user in _.users if user.admin]", False)["output"])
    PYTHON
    output = shell_output("#{libexec}/bin/python query.py users.json")
    assert_match "Ada", output
    refute_match "Bob", output
  end
end
