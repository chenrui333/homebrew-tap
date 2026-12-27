class Terrascope < Formula
  include Language::Python::Virtualenv

  desc "Braille terminal world map with live weather, aircraft, and earthquake layers"
  homepage "https://github.com/a-shygun/Terrascope"
  url "https://files.pythonhosted.org/packages/93/bb/9e61ddf14f00a37bd3578709d4271ba86c7218c045d6ad96e706ac14d017/terrascope-1.1.0.tar.gz"
  sha256 "a7f06d9ba52c3e133fc7ee3d14e215b035cecdcb26f2d91a9164d1d95f9098df"
  license "MIT"
  head "https://github.com/a-shygun/Terrascope.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3f6b234364e56d423e4a2376a900b0920b45e11f1149d315214b9d75776255cb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "16b4cbc674a614e659b564f5536646ecddb98268eec5538777edb8e04238a989"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4848fbf1c21fceec30d7b4a117a44ceb8a27aad406954e10715133b518c152f6"
    sha256 cellar: :any,                 arm64_linux:   "5945df34b02aa230341ce5930c4cb648d5f76b865140dc1c71ca0add9f7205b9"
    sha256 cellar: :any,                 x86_64_linux:  "09ee7f24028966d8f71a709bf40d341b090893e14b7b563f05f495c1f088533e"
  end

  depends_on "cython" => :build
  depends_on "libyaml"
  depends_on "numpy" => :no_linkage
  depends_on "pillow" => :no_linkage
  depends_on "python@3.15"

  # babel rejects newer releases of hatchling.
  pypi_packages exclude_packages: %w[numpy pillow],
                extra_packages:   %w[
                  babel calver flit-core hatchling==1.27.0 poetry-core setuptools setuptools-scm tomlkit
                  vcs-versioning
                ]

  resource "babel" do
    url "https://files.pythonhosted.org/packages/32/44/744169ce3677a541439bc9506ef08bd85674e9d6e3895ebe5a87ff65fb7a/babel-2.19.0.tar.gz"
    sha256 "fddd2cbbbac7c299af3c2880be23609c331bd94f0912baca6cb0abfe054dfc27"
  end

  resource "calver" do
    url "https://files.pythonhosted.org/packages/4a/96/0c57e3e228ffc54074867406b659b197678674f1f0bf600d114965289834/calver-2025.10.20.tar.gz"
    sha256 "c98b376c2424642224d456b2f70c51402343e008c63d204634665e1a2a2835f5"
  end

  resource "flit-core" do
    url "https://files.pythonhosted.org/packages/d3/8b/0370578a456986d6995344967a479dd5c9d4e064681550c2a9594bb58b4a/flit_core-4.2.0.tar.gz"
    sha256 "84e4e4d8fdd45ba2613800a3ebc6834de26d47ec9746efc3719f94181137b460"
  end

  resource "hatchling" do
    url "https://files.pythonhosted.org/packages/8f/8a/cc1debe3514da292094f1c3a700e4ca25442489731ef7c0814358816bb03/hatchling-1.27.0.tar.gz"
    sha256 "971c296d9819abb3811112fc52c7a9751c8d381898f36533bb16f9791e941fd6"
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

  resource "pyshp" do
    url "https://files.pythonhosted.org/packages/56/cb/cae1e66f9a3d60746392840f2adba0875ee0a7067caff15cf185cf535d2b/pyshp-3.2.0.tar.gz"
    sha256 "1dfd0c1e4a6fe8afabf891ff2d51d2ed64be957b4b28c8f8456dc54ab3f81990"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
    sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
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

  resource "vcs-versioning" do
    url "https://files.pythonhosted.org/packages/ad/e7/2a691db7d076b75d099fdba1a14cd966931f2aeb591e77f6d22f15097326/vcs_versioning-2.6.0.tar.gz"
    sha256 "22e9159288e2d8bca2fa6f6c31c34c9c66aec157f60e9e526f5d160d2516d60f"
  end

  deny_network_access!

  def install
    build_resources = %w[
      setuptools
      flit-core
      packaging
      pathspec
      calver
      trove-classifiers
      vcs-versioning
      setuptools-scm
      pluggy
      poetry-core
      tomlkit
      hatchling
      babel
    ]

    ENV.append_path "PYTHONPATH", formula_opt_libexec("cython")/Language::Python.site_packages("python3.15")

    venv = virtualenv_create(libexec, "python3.15")
    build_resources.each do |name|
      venv.pip_install resource(name), build_isolation: false
    end
    venv.pip_install resources.reject { |resource| build_resources.include?(resource.name) }, build_isolation: false
    venv.pip_install_and_link buildpath, build_isolation: false
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/terrascope --version")

    output = shell_output("#{bin}/terrascope --offline --cache-dir #{testpath}/cache --show-paths")
    assert_match "#{testpath}/cache/terrascope.log", output
    assert_match "off (offline)", output

    output = shell_output("#{bin}/terrascope --set app.min_terminal_width=99 --dump-config")
    assert_match "min_terminal_width: 99", output

    output = shell_output("#{bin}/terrascope --set nope=1 2>&1", 2)
    assert_match "unknown setting 'nope'", output
  end
end
