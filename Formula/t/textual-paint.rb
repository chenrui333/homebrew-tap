class TextualPaint < Formula
  include Language::Python::Virtualenv

  desc "MS Paint in the terminal, with ANSI art and image support"
  homepage "https://github.com/1j01/textual-paint"
  url "https://github.com/1j01/textual-paint/archive/refs/tags/v0.4.0.tar.gz"
  sha256 "64c95a833cd5cebfcfbab6646f7a1018ce63551fbfe2f2b675ad48e82dd4e31e"
  license "MIT"
  head "https://github.com/1j01/textual-paint.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4e827d7890e9411d9459624d7ac78f451c132c2bda97d4202ef3e9bdab06c98f"
    sha256 cellar: :any_skip_relocation, all: "c187b1cc59626ed9c78175b8d0c991ef96f7b949af861c59afed566aa10a64bb"
  end

  depends_on "python-setuptools" => :build
  depends_on "pillow" => :no_linkage
  depends_on "python@3.15"

  # Textual is updated by hand: 0.38.1 requires tree-sitter-languages, which has no sdist or Python 3.15 wheel,
  # so pip cannot resolve it. Textual only imports tree-sitter when it is available.
  # The other upstream requirements are listed here because the main package cannot be resolved either.
  # TODO: unpin pyfiglet when upstream drops 0.8, which imports the removed `pkg_resources` module.
  pypi_packages package_name:     "",
                exclude_packages: "setuptools",
                extra_packages:   %w[
                  calver coherent-licensed flit-core hatchling importlib-metadata markdown-it-py[linkify,plugins]
                  packaging pathspec pluggy poetry-core pyfiglet==1.0.4 pyperclip==1.8.2 rich==13.4.2
                  setuptools-scm stransi==0.3.0 tomlkit trove-classifiers typing-extensions vcs-versioning
                ]

  resource "textual" do
    url "https://files.pythonhosted.org/packages/f6/77/0d0eba76ac68d08f87906a2dda06f62b761f97512f8ce434dd0dea521a6e/textual-0.38.1.tar.gz"
    sha256 "504c934c3281217a29e7a95d498aacb7fbc629f6430895f7ac51ea7ba66e5d99"

    livecheck do
      skip "Pinned by textual-paint"
    end
  end

  resource "calver" do
    url "https://files.pythonhosted.org/packages/4a/96/0c57e3e228ffc54074867406b659b197678674f1f0bf600d114965289834/calver-2025.10.20.tar.gz"
    sha256 "c98b376c2424642224d456b2f70c51402343e008c63d204634665e1a2a2835f5"
  end

  resource "coherent-licensed" do
    url "https://files.pythonhosted.org/packages/cd/e9/63d2dcccb5496cc99d96f29a8a5f3e2c6ed0bba7fedb840862f92816ee17/coherent_licensed-0.5.2.tar.gz"
    sha256 "d8071403ce742d3ac3592ddc4fb7057a46caffb415b928b4d52802e5f208416d"
  end

  resource "flit-core" do
    url "https://files.pythonhosted.org/packages/69/59/b6fc2188dfc7ea4f936cd12b49d707f66a1cb7a1d2c16172963534db741b/flit_core-3.12.0.tar.gz"
    sha256 "18f63100d6f94385c6ed57a72073443e1a71a4acb4339491615d0f16d6ff01b2"
  end

  resource "hatchling" do
    url "https://files.pythonhosted.org/packages/7a/f1/e47b937226ae3b093bbd0132eb0b7ee5bfad12c2b5324afd10ae49946b05/hatchling-1.33.0.tar.gz"
    sha256 "4c422bd4d554fcff5de5b73e9596f85e41e9f97f7e553d8f7595ecb31a627bef"
  end

  resource "importlib-metadata" do
    url "https://files.pythonhosted.org/packages/a6/91/0ef39e4ef4407de276289a3759977ac3a8cc546f59c55d725750eae3f41b/importlib_metadata-10.2.0.tar.gz"
    sha256 "9413a2029fd9ca5669d27f1386071bbfe3c7ebca0545692ec975088241fe1d79"
  end

  resource "linkify-it-py" do
    url "https://files.pythonhosted.org/packages/eb/8a/96f4a7347bf753e2b383d4b6234ad3a913549015472884c85ff3705b6663/linkify_it_py-2.2.3.tar.gz"
    sha256 "a0b0f5a80780d0898e414976c3f1aebba64247f2cdcefaa3f9565a8e1af7a767"
  end

  resource "markdown-it-py" do
    url "https://files.pythonhosted.org/packages/d6/42/7307c420a8571c10f5a10ecc9f5cccbb433093f4ba69e03f32efb09e05e6/markdown_it_py-4.4.0.tar.gz"
    sha256 "fd3818d620986c906b06e15cd8d2013a55fe58c948ce1fe6f2ebf926145a0503"
  end

  resource "mdit-py-plugins" do
    url "https://files.pythonhosted.org/packages/29/89/fdbd5e6b47375564709eacb00d1c546e5f707d2a4e834e40ba8e7f77460d/mdit_py_plugins-0.8.0.tar.gz"
    sha256 "7a6e8cfb7e01906ea60ac6d81b2375090a06e32484fcf2f6aa55dd56b00c3c26"
  end

  resource "mdurl" do
    url "https://files.pythonhosted.org/packages/d6/54/cfe61301667036ec958cb99bd3efefba235e65cdeb9c84d24a8293ba1d90/mdurl-0.1.2.tar.gz"
    sha256 "bb413d29f5eea38f31dd4754dd7377d4465116fb207585f97bf925588687c1ba"
  end

  resource "ochre" do
    url "https://files.pythonhosted.org/packages/2a/dc/c9f58298ce87564913e3e3c2eac0c9c1d93fe5d864d54975a66820bd6a44/ochre-0.4.0.tar.gz"
    sha256 "ecbd7632416038f925dc1cc7446c2b863246c36a1c44bb73d7e0fcc773e3c716"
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

  resource "pyfiglet" do
    url "https://files.pythonhosted.org/packages/c8/e3/0a86276ad2c383ce08d76110a8eec2fe22e7051c4b8ba3fa163a0b08c428/pyfiglet-1.0.4.tar.gz"
    sha256 "db9c9940ed1bf3048deff534ed52ff2dafbbc2cd7610b17bb5eca1df6d4278ef"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/79/ed/5d12f19e8ad5e6a2ba0e1e10cdb1de6ee77a266065dc893645412aeb82bc/pygments-2.21.1.tar.gz"
    sha256 "53c6f74de0141a082ac434e208b3f467b4698804b75b40e5e1570f331b04243d"
  end

  resource "pyperclip" do
    url "https://files.pythonhosted.org/packages/a7/2c/4c64579f847bd5d539803c8b909e54ba087a79d01bb3aba433a95879a6c5/pyperclip-1.8.2.tar.gz"
    sha256 "105254a8b04934f0bc84e9c24eb360a591aaf6535c9def5f29d92af107a9bf57"
  end

  resource "rich" do
    url "https://files.pythonhosted.org/packages/e3/12/67d0098eb77005f5e068de639e6f4cfb8f24e6fcb0fd2037df0e1d538fee/rich-13.4.2.tar.gz"
    sha256 "d653d6bccede5844304c605d5aac802c7cf9621efd700b46c7ec2b51ea914898"
  end

  resource "setuptools-scm" do
    url "https://files.pythonhosted.org/packages/85/d8/fc143f88819ccf10ba2388ba86732ee2de193e578234e25a783f6cc14bf7/setuptools_scm-10.3.4.tar.gz"
    sha256 "a69f28bfc245608781205e912faae437c2b2165773afa4e7b979d77447a69dd2"
  end

  resource "stransi" do
    url "https://files.pythonhosted.org/packages/fe/96/d72e9fd64f11502e37ec397a912bba4a81cbe195a07e0cd4d5b5a6268de7/stransi-0.3.0.tar.gz"
    sha256 "2ba0195f935a8a152ad1921b25e14e7e78c549948d2ef0f63a6a5d9ab4625830"
  end

  resource "tomlkit" do
    url "https://files.pythonhosted.org/packages/c9/85/4a7c68111c057a6498f5bc721ef93b388b420bb31d7020759f18a5f0c2ec/tomlkit-0.15.3.tar.gz"
    sha256 "b3c3020ec1a4bd469d12e31fb4da938e7f6ba758cdbec3fd9047db63120eaf81"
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

  resource "zipp" do
    url "https://files.pythonhosted.org/packages/18/05/ba1458dee0ac485b2a01071c1b88f5199fe878a485df482e10e1ef2205cc/zipp-4.1.2.tar.gz"
    sha256 "cf474b90b07ea932637e17c6b9479de2b2882900b0d311bdaf4f5c000a15a97f"
  end

  deny_network_access!

  def install
    build_resources = %w[
      calver flit-core coherent-licensed packaging pathspec poetry-core tomlkit trove-classifiers vcs-versioning
      setuptools-scm pluggy hatchling
    ]

    venv = virtualenv_create(libexec, "python3.15")
    build_resources.each do |name|
      venv.pip_install resource(name), build_isolation: false
    end
    venv.pip_install resources.reject { |r| build_resources.include?(r.name) }, build_isolation: false

    # TODO: remove when upstream supports Pillow 10, which removed `ImageFont.getsize`.
    inreplace "src/textual_paint/rasterize_ansi_art.py", "font.getsize('A')", "map(round, font.getbbox('A')[2:])"
    venv.pip_install_and_link buildpath, build_isolation: false
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/textual-paint --version")

    (testpath/"art.ans").write "\e[48;2;255;0;0mHi\e[0m\n"
    (testpath/"convert.py").write <<~PYTHON
      from PIL import Image
      from textual_paint.ansi_art_document import AnsiArtDocument

      document = AnsiArtDocument.from_ansi(open("art.ans").read())
      open("art.png", "wb").write(document.encode_image_format("PNG"))
      image = Image.open("art.png")
      print(document.get_plain().strip(), image.size, image.getpixel((0, 0)))
    PYTHON
    assert_equal "Hi (2, 1) (255, 0, 0)", shell_output("#{libexec}/bin/python convert.py").chomp

    # Run the interface without a terminal and save the screen it draws.
    ENV["TEXTUAL_DRIVER"] = "textual.drivers.headless_driver:HeadlessDriver"
    ENV["TEXTUAL_SCREENSHOT"] = "3"
    ENV["COLUMNS"] = "120"
    system bin/"textual-paint", "art.ans"
    assert_match "art.ans", testpath.glob("*.svg").first.read
  end
end
