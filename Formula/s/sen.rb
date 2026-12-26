class Sen < Formula
  include Language::Python::Virtualenv

  desc "Terminal user interface for Docker and Podman"
  homepage "https://github.com/TomasTomecek/sen"
  url "https://github.com/TomasTomecek/sen/archive/refs/tags/0.8.1.tar.gz"
  sha256 "dcf3989655282bef1b026acb67a1612bcaa4ec9ec73c2e125d50f66fb4710d39"
  license "MIT"
  head "https://github.com/TomasTomecek/sen.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d56d5b9b7bf876d703778c75d8c1ad47769a6a4f3800b01600fe8e3dabaf9a0d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d687fd554fc3f12943dbfbe39db68b29dab6aa6c02be39eccd95fb1333c64455"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f047572ecb71b7100808692a1af584594aa6cc14fe3e4b3ad42e94436c7c129b"
    sha256 cellar: :any,                 arm64_linux:   "752e0543f2a12e945d64ab2c40d063623da957ebb3b8f5b67bc63d9008b055c4"
    sha256 cellar: :any,                 x86_64_linux:  "b4c6105d795eb9c4d8a1000a45c18bd5bb7e9c4f85d036d8308c035b0142fc05"
  end

  depends_on "python-setuptools" => :build
  depends_on "certifi" => :no_linkage
  depends_on "python@3.15"

  # TODO: unpin urwid when sen stops using `Frame.set_body` and `Columns.widget_list`, which urwid 5 removed.
  pypi_packages exclude_packages: %w[certifi setuptools],
                extra_packages:   %w[
                  calver flit-core hatch-vcs hatchling packaging pathspec pluggy poetry-core setuptools-scm
                  tomlkit trove-classifiers urwid==3.0.5 vcs-versioning
                ]

  resource "calver" do
    url "https://files.pythonhosted.org/packages/4a/96/0c57e3e228ffc54074867406b659b197678674f1f0bf600d114965289834/calver-2025.10.20.tar.gz"
    sha256 "c98b376c2424642224d456b2f70c51402343e008c63d204634665e1a2a2835f5"
  end

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"
  end

  resource "docker" do
    url "https://files.pythonhosted.org/packages/88/7f/731ff914b0255d3d065f45fd4e626d4b8c95dbcbaada049f337a6ac16410/docker-7.2.0.tar.gz"
    sha256 "cebb93773d334f778e023a7ee352a8d6e13ab1bd3b863a4d4a59dec897df43ac"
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

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"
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

  resource "urwid" do
    url "https://files.pythonhosted.org/packages/b1/59/67cd42db7c549c0c106d2b56d2d2ec1915c459e0a92722029efc5359e871/urwid-3.0.5.tar.gz"
    sha256 "24be27ffafdb68c09cd95dc21b60ccfd02843320b25ce5feee1708b34fad5a23"
  end

  resource "urwidtrees" do
    url "https://files.pythonhosted.org/packages/f0/41/1467035f7dcb2c0cf9935d4a6014d7d8eab2e5a4520a88b6df185f1e82e2/urwidtrees-1.1.1.tar.gz"
    sha256 "ea20a80ebae839bd31181454496247737042cc9204c534e44423ff96fae03b2b"
  end

  resource "vcs-versioning" do
    url "https://files.pythonhosted.org/packages/ad/e7/2a691db7d076b75d099fdba1a14cd966931f2aeb591e77f6d22f15097326/vcs_versioning-2.6.0.tar.gz"
    sha256 "22e9159288e2d8bca2fa6f6c31c34c9c66aec157f60e9e526f5d160d2516d60f"
  end

  resource "wcwidth" do
    url "https://files.pythonhosted.org/packages/26/a7/47de4acf6d05145685a9c8ac9de666af935a1cf491197e8add76d4c4f21d/wcwidth-0.9.6.tar.gz"
    sha256 "17ed780897b9dcc95eb71324425b2bc0500a6f4d4f2461db6ac4fd212daa3f3c"
  end

  # Include the subpackages in the wheel.
  patch do
    url "https://github.com/TomasTomecek/sen/commit/0e7cfda461aee850e6a4cac26849488c91e90ef1.patch?full_index=1"
    sha256 "7cec53d3658bdff10507813140d0675608384ecb228c2231b6f1df4ff65055ef"
    type :unofficial
    resolves "https://github.com/TomasTomecek/sen/pull/190"
  end

  deny_network_access!

  def install
    build_resources = %w[
      calver flit-core packaging pathspec poetry-core tomlkit trove-classifiers vcs-versioning setuptools-scm
      pluggy hatchling hatch-vcs
    ]

    venv = virtualenv_create(libexec, "python3.15")
    build_resources.each do |name|
      venv.pip_install resource(name), build_isolation: false
    end
    venv.pip_install resources.reject { |r| build_resources.include?(r.name) }, build_isolation: false
    venv.pip_install_and_link buildpath, build_isolation: false
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    ENV["DOCKER_HOST"] = "unix://#{testpath}/missing.sock"
    output = shell_output("#{bin}/sen 2>&1", 1)
    assert_match "Error: can't establish connection to docker daemon", output
    refute_match "Traceback", output

    (testpath/"render.py").write <<~PYTHON
      from sen import __version__
      from sen.tui.widgets.list.common import ScrollableListBox
      from sen.util import humanize_bytes

      print(__version__)
      print(humanize_bytes(1536))
      for line in ScrollableListBox(None, "first\\nsecond\\nthird").render((10, 3)).text:
          print(line.decode().rstrip())
    PYTHON
    output = shell_output("#{libexec}/bin/python render.py")
    assert_equal [version.to_s, "1.50 kB", "first", "second", "third"], output.lines.map(&:chomp)
  end
end
