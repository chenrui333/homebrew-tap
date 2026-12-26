class Ktool < Formula
  include Language::Python::Virtualenv

  desc "Mach-O and Objective-C analysis toolkit with a terminal UI"
  homepage "https://github.com/0cyn/ktool"
  url "https://files.pythonhosted.org/packages/80/35/fb6db12c0fae6cbdce5832ceb6ae1238e6b20aa4d6b7108ce61ad9e110c5/k2l-2.0.0.tar.gz"
  sha256 "eba4058f1badb24eda1eae0b341fa2134b73b2e9e140192c6a427762fb07d758"
  license "MIT"
  head "https://github.com/0cyn/ktool.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "73c32f87fa9b9883df9e991a2f82d928cef07d77308c7bec729ef37a713100e0"
    sha256 cellar: :any_skip_relocation, all: "098a3483be9f083c0bb8d960211aea2f3c5728dfaac80f7c08432b987ca23c6d"
  end

  depends_on "python-setuptools" => :build
  depends_on "python@3.15"

  pypi_packages package_name:     "k2l",
                exclude_packages: "setuptools",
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

  resource "kimg4" do
    url "https://files.pythonhosted.org/packages/31/24/96ce0f7f686681a9a709ab619dd8a385226d84a251fab979a3fec2975850/kimg4-0.1.1.tar.gz"
    sha256 "cec41e94593b070cbee107aa00d2d7207f335c5c5f8d51ab9a2b5c2fd3f8932a"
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

  resource "pyaes" do
    url "https://files.pythonhosted.org/packages/44/66/2c17bae31c906613795711fc78045c285048168919ace2220daa372c7d72/pyaes-1.6.1.tar.gz"
    sha256 "02c1b1405c38d3c370b085fb952dd8bea3fadcee6411ad99f312cc129c536d8f"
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

    # Setuptools 82 dropped pkg_resources.
    # TODO: Remove in the first release with https://github.com/0cyn/ktool/pull/66
    inreplace "src/ktool/util.py" do |s|
      s.gsub! "import pkg_resources", "import importlib.metadata"
      s.gsub! "pkg_resources.get_distribution('k2l').version", "importlib.metadata.version('k2l')"
      s.gsub! "pkg_resources.DistributionNotFound", "importlib.metadata.PackageNotFoundError"
    end
    inreplace "src/ktool/ktool_script.py", <<~OLD, "import packaging.version\n"
      try:
          # noinspection PyProtectedMember
          from pkg_resources import packaging
      except ImportError:
          # noinspection PyProtectedMember
          from pkg_resources._vendor import packaging
    OLD
    venv.pip_install_and_link buildpath, build_isolation: false
  end

  test do
    ENV["KTOOL_NO_UPDATE_CHECK"] = "1"
    assert_match version.to_s, shell_output("#{bin}/ktool -V")

    dylib = test_fixtures("mach/x86_64.dylib")
    assert_match "_add", shell_output("#{bin}/ktool symbols --exports #{dylib}")
    assert_match "libSystem.B.dylib", shell_output("#{bin}/ktool list --linked #{dylib}")

    system bin/"ktool", "edit", "--iname", "@rpath/libbrew.dylib", "--out", testpath/"libbrew.dylib", dylib
    assert_match "Install Name: @rpath/libbrew.dylib", shell_output("#{bin}/ktool info libbrew.dylib")

    (testpath/"notes.txt").write "not a Mach-O file"
    assert_match "is not a valid MachO Binary", shell_output("#{bin}/ktool file notes.txt 2>&1", 2)
  end
end
