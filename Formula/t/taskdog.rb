class Taskdog < Formula
  include Language::Python::Virtualenv

  desc "Task manager with CLI, TUI, and local REST API server"
  homepage "https://github.com/Kohei-Wada/taskdog"
  url "https://github.com/Kohei-Wada/taskdog/archive/refs/tags/v0.32.0.tar.gz"
  sha256 "52767cb5e018dc8b93edf334b6f36c826b6197b5ee0261b92eb9f35f3f468cf0"
  license "MIT"
  head "https://github.com/Kohei-Wada/taskdog.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ef7d837c968764504bef22bd89dc12f8fc65974a24ecb0feb658edadbb420d98"
    sha256 cellar: :any, arm64_tahoe:   "7ff1253be2dcf55c09022393e03c8874290de3c41ef5057d04c9dc634685e204"
    sha256 cellar: :any, arm64_sequoia: "c3300e4abc4f0914779a30a16255e765060805e267efc526f5ffa5143f91e870"
    sha256 cellar: :any, arm64_linux:   "994884f3781eaeadd11dc741345fd4bb80bc078314884b54fe39725c05a9a7ed"
    sha256 cellar: :any, x86_64_linux:  "4fb22332bdb1f40fe50c91e8526a5cac15dc2f90e0eab055b03c9278dc68e341"
  end

  depends_on "maturin" => :build
  depends_on "rust" => :build # for watchfiles
  depends_on "certifi" => :no_linkage
  depends_on "libyaml"
  depends_on "pydantic" => :no_linkage
  depends_on "python@3.14"

  # The workspace root has no dependencies; resolve the four installed packages' requirements.
  pypi_packages package_name:     "",
                exclude_packages: %w[certifi pydantic],
                extra_packages:   %w[
                  alembic calver click cython dunamai fastapi flit-core<4 hatch-fancy-pypi-readme hatch-vcs
                  hatchling holidays httpx jinja2 packaging pathspec pdm-backend pluggy poetry-core
                  python-dateutil python-multipart python-sbom-backend rich setuptools setuptools-scm
                  sqlalchemy textual textual-plotext tomlkit trove-classifiers uv-dynamic-versioning
                  uvicorn[standard] vcs-versioning websockets wheel
                ]

  resource "setuptools-for-httptools" do
    self.name = "setuptools"
    url "https://files.pythonhosted.org/packages/4f/db/cfac1baf10650ab4d1c111714410d2fbb77ac5a616db26775db562c8fab2/setuptools-82.0.1.tar.gz"
    sha256 "7d872682c5d01cfde07da7bccc7b65469d3dca203318515ada1de5eda35efbf9"

    livecheck do
      skip "Second setuptools version, for httptools"
    end
  end

  resource "alembic" do
    url "https://files.pythonhosted.org/packages/93/1c/00909e0fbebad2121d916fdcab044cae988146680e9ee4387ba25fef8747/alembic-1.20.1.tar.gz"
    sha256 "83490def1f723413db5096591f7609ac52544805be93849170088ed04f5a2e0b"
  end

  resource "annotated-doc" do
    url "https://files.pythonhosted.org/packages/0b/7d/bdbf3062e5dae31da8b3de1e3269110beb93d268df4a7f6d22b167c6cee0/annotated_doc-0.0.7.tar.gz"
    sha256 "0a30ef8f5322a4173720ae6712dc9a5e58f5a19868f3f167b4b5778db066c2b5"
  end

  resource "anyio" do
    url "https://files.pythonhosted.org/packages/a1/98/7e457a3b014976887a050561955c0b76e1e7e2d6e27b78ecef2ef80518f2/anyio-4.16.0.tar.gz"
    sha256 "59bb03251907983d1603d27c3087ddb1e93299ea2163adcdba37899a4fb12ffb"
  end

  resource "calver" do
    url "https://files.pythonhosted.org/packages/4a/96/0c57e3e228ffc54074867406b659b197678674f1f0bf600d114965289834/calver-2025.10.20.tar.gz"
    sha256 "c98b376c2424642224d456b2f70c51402343e008c63d204634665e1a2a2835f5"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "cython" do
    url "https://files.pythonhosted.org/packages/98/de/dff7f5fcfd06a947b16bbd66568e3e8f291cd9a17c35fd04b43b5a7ad3bf/cython-3.3.2.tar.gz"
    sha256 "e789d9fd939b74fb8c572fc2b689e3b14bd141ba95243693a546064c8179a1d3"
  end

  resource "dunamai" do
    url "https://files.pythonhosted.org/packages/18/82/51a4e2ed9a7fef19888e5e0ba9a493c8f1878ab89b10b05cc9564b4f5df8/dunamai-1.26.5.tar.gz"
    sha256 "b1435d8d2b0aceef240cde8e8f6ba910e85b1aa0e22fa9e21454d2d22fb0a89c"
  end

  resource "fastapi" do
    url "https://files.pythonhosted.org/packages/af/d7/01905eb5767d515e69ba920cb0d498ec5d7d496840b16a6a9619caa042a2/fastapi-0.168.5.tar.gz"
    sha256 "7d3b4f4377ac398b9e5ccb4bce7aa51f59151b871c6589cb09d5f6ec13e49706"
  end

  resource "flit-core" do
    url "https://files.pythonhosted.org/packages/69/59/b6fc2188dfc7ea4f936cd12b49d707f66a1cb7a1d2c16172963534db741b/flit_core-3.12.0.tar.gz"
    sha256 "18f63100d6f94385c6ed57a72073443e1a71a4acb4339491615d0f16d6ff01b2"
  end

  resource "h11" do
    url "https://files.pythonhosted.org/packages/01/ee/02a2c011bdab74c6fb3c75474d40b3052059d95df7e73351460c8588d963/h11-0.16.0.tar.gz"
    sha256 "4e35b956cf45792e4caa5885e69fba00bdbc6ffafbfa020300e549b208ee5ff1"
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

  resource "holidays" do
    url "https://files.pythonhosted.org/packages/cf/78/36a8a5913b8db1c61e6de5e804f224aef9913646749bc03dbcc8aba1898c/holidays-0.111.tar.gz"
    sha256 "6e1708204b0abe0c919e6c71472f36abbcbb7aa2afbe895c31ecb041c2278b18"
  end

  resource "httpcore" do
    url "https://files.pythonhosted.org/packages/06/94/82699a10bca87a5556c9c59b5963f2d039dbd239f25bc2a63907a05a14cb/httpcore-1.0.9.tar.gz"
    sha256 "6e34463af53fd2ab5d807f399a9b45ea31c3dfa2276f15a2c3f00afff6e176e8"
  end

  resource "httptools" do
    url "https://files.pythonhosted.org/packages/3a/ec/deed52912ab7ca6c0b12859330c571c60c61d7267b341b28951fcbf13694/httptools-0.9.0.tar.gz"
    sha256 "d484ebb7e3a3f3597b0f645fbd1b85633674ca808c1f5ba11c2caf7c66f5c8b6"
  end

  resource "httpx" do
    url "https://files.pythonhosted.org/packages/9a/d5/b4d2c4d397b7c0222635cd069098f232fb5cba31f6749e77b339e263b52c/httpx-0.29.0.tar.gz"
    sha256 "700928ee6c1f4213795e67c47eba8f8553639069fea89199f71d654e38edc593"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/f4/93/83426e4c44739bb1a111a50d9bbb4a6153da9626b0a662a5abf646d95a02/idna-3.22.tar.gz"
    sha256 "136575f565152762663bf6bd8c7f11b78fc2e31c9b7bc2305c5a7bc61b7788ed"
  end

  resource "jinja2" do
    url "https://files.pythonhosted.org/packages/df/bf/f7da0350254c0ed7c72f3e33cef02e048281fec7ecec5f032d4aac52226b/jinja2-3.1.6.tar.gz"
    sha256 "0137fb05990d35f1275a587e9aee6d56da821fc83491a0fb838183be43f66d6d"
  end

  resource "linkify-it-py" do
    url "https://files.pythonhosted.org/packages/eb/8a/96f4a7347bf753e2b383d4b6234ad3a913549015472884c85ff3705b6663/linkify_it_py-2.2.3.tar.gz"
    sha256 "a0b0f5a80780d0898e414976c3f1aebba64247f2cdcefaa3f9565a8e1af7a767"
  end

  resource "mako" do
    url "https://files.pythonhosted.org/packages/5a/09/e07c4b5579a79f4b16f8d4f29f6c54514ac787c4ad506b8c4f28a0e6b0bf/mako-1.4.3.tar.gz"
    sha256 "cd6537fe88d5fec315c55c2f8529bc4ce7a9a352ad7db3eeaa6a66e2dd4ec37a"
  end

  resource "markdown-it-py" do
    url "https://files.pythonhosted.org/packages/d6/42/7307c420a8571c10f5a10ecc9f5cccbb433093f4ba69e03f32efb09e05e6/markdown_it_py-4.4.0.tar.gz"
    sha256 "fd3818d620986c906b06e15cd8d2013a55fe58c948ce1fe6f2ebf926145a0503"
  end

  resource "markupsafe" do
    url "https://files.pythonhosted.org/packages/38/9b/e422a865e1d5d57d0e509b4e0bf1c1a70a7f6382c29a5aa428df994c8bc8/markupsafe-3.0.4.tar.gz"
    sha256 "2e9ad7dd851bf45fab9f75cbff4cb493fee9979e8d8c7c9c3ee119022518edd6"
  end

  resource "mdit-py-plugins" do
    url "https://files.pythonhosted.org/packages/29/89/fdbd5e6b47375564709eacb00d1c546e5f707d2a4e834e40ba8e7f77460d/mdit_py_plugins-0.8.0.tar.gz"
    sha256 "7a6e8cfb7e01906ea60ac6d81b2375090a06e32484fcf2f6aa55dd56b00c3c26"
  end

  resource "mdurl" do
    url "https://files.pythonhosted.org/packages/d6/54/cfe61301667036ec958cb99bd3efefba235e65cdeb9c84d24a8293ba1d90/mdurl-0.1.2.tar.gz"
    sha256 "bb413d29f5eea38f31dd4754dd7377d4465116fb207585f97bf925588687c1ba"
  end

  resource "opentelemetry-api" do
    url "https://files.pythonhosted.org/packages/ce/34/4c10355ecd42186c1b6585ec1bb8515e7ea2b62aa271664feb60f723e9e1/opentelemetry_api-1.46.2.tar.gz"
    sha256 "8d740299afccbd592fce4e3b37cb48f5f4719ed1ace5415b6e5db9654725ad16"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "pathspec" do
    url "https://files.pythonhosted.org/packages/5a/82/42f767fc1c1143d6fd36efb827202a2d997a375e160a71eb2888a925aac1/pathspec-1.1.1.tar.gz"
    sha256 "17db5ecd524104a120e173814c90367a96a98d07c45b2e10c2f3919fff91bf5a"
  end

  resource "pdm-backend" do
    url "https://files.pythonhosted.org/packages/fc/d5/a82f533ed51f91a2183faf67a1fcb3b759615ffeca95d05b3e7648bf84bf/pdm_backend-2.5.0.tar.gz"
    sha256 "7953b994563d3151755e3364b9d0cfe817ed0eaecdf27c8f777f412d26bcd98a"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/b8/8d/c3b0840a40572d99481fdec63432d5c628be59b9757f1c94252c6196a8b6/platformdirs-4.16.0.tar.gz"
    sha256 "95b650a05a7ff99a7b1dc618e19ae3fd4711431d0bd42fef3ece7d4014b6a2ef"
  end

  resource "plotext" do
    url "https://files.pythonhosted.org/packages/c9/d7/f75f397af966fe252d0d34ffd3cae765317fce2134f925f95e7d6725d1ce/plotext-5.3.2.tar.gz"
    sha256 "52d1e932e67c177bf357a3f0fe6ce14d1a96f7f7d5679d7b455b929df517068e"
  end

  resource "pluggy" do
    url "https://files.pythonhosted.org/packages/bf/db/7fc19e6f2dc92a966727031389fc2e08b558f0f25eb7403c1119ad4713cd/pluggy-1.7.0.tar.gz"
    sha256 "d1eaa46ebb595891b860ab086b4d09c8588af65ebd4361b8e8f4bb8920b90ba8"
  end

  resource "poetry-core" do
    url "https://files.pythonhosted.org/packages/42/b5/50f1fda26c4fe5b1d6ce5cdf0391bdfa1ca12fdcb8ad68344d5cf678fc90/poetry_core-2.5.0.tar.gz"
    sha256 "81d04c9253b19d0604718268d781867c8f7b2128e5b25bbf1e84141eec6b89c4"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/79/ed/5d12f19e8ad5e6a2ba0e1e10cdb1de6ee77a266065dc893645412aeb82bc/pygments-2.21.1.tar.gz"
    sha256 "53c6f74de0141a082ac434e208b3f467b4698804b75b40e5e1570f331b04243d"
  end

  resource "python-dateutil" do
    url "https://files.pythonhosted.org/packages/18/39/b3927f3616f6223832f9b760e4208e8a7c7e1dea2b4d9ad7d32a5d214c3a/python_dateutil-4.0.0.tar.gz"
    sha256 "d7295ff14fdc0f92f662100bfb6c551d160ca090f2939f1ec5b9794265c03f06"
  end

  resource "python-dotenv" do
    url "https://files.pythonhosted.org/packages/82/6c/4ad2b1fd498588b670e69dede1e18e9e12674789105b7bf0e373abbd06f2/python_dotenv-1.2.5.tar.gz"
    sha256 "1167a9181eac99aaee333b23145ef2c9c4f616bb079738aa7f4ccd2bbcaac245"
  end

  resource "python-multipart" do
    url "https://files.pythonhosted.org/packages/fa/17/7e96d50b03f937bdd5702269da3c680d4fcd483f29d7caa6a38696332743/python_multipart-0.0.37.tar.gz"
    sha256 "fb853e2f2e160cd6139a296c638bb656ab78c5fd37ae07b73e50801b7d936808"
  end

  resource "python-sbom-backend" do
    url "https://files.pythonhosted.org/packages/d7/6a/9751679fadb651ca4566fef14e5c7edad316ef885e6f5f5a089c4ffc5ba6/python_sbom_backend-0.1.2.tar.gz"
    sha256 "2c84213b403651550fe36053b90ef825346d20d69f93f56e835950b824bf13e4"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
    sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
  end

  resource "rich" do
    url "https://files.pythonhosted.org/packages/c0/8f/0722ca900cc807c13a6a0c696dacf35430f72e0ec571c4275d2371fca3e9/rich-15.0.0.tar.gz"
    sha256 "edd07a4824c6b40189fb7ac9bc4c52536e9780fbbfbddf6f1e2502c31b068c36"
  end

  resource "setuptools" do
    url "https://files.pythonhosted.org/packages/70/b3/c19426f783614d625699a4b247faf628ea9ab1db228674491767b417f9e1/setuptools-84.2.1.tar.gz"
    sha256 "3ff8b3b5492a0aa66960f4419365a86b84e013070d4313e4d4a6894f5d64d6bc"
  end

  resource "setuptools-scm" do
    url "https://files.pythonhosted.org/packages/85/d8/fc143f88819ccf10ba2388ba86732ee2de193e578234e25a783f6cc14bf7/setuptools_scm-10.3.4.tar.gz"
    sha256 "a69f28bfc245608781205e912faae437c2b2165773afa4e7b979d77447a69dd2"
  end

  resource "sqlalchemy" do
    url "https://files.pythonhosted.org/packages/a2/bb/5779a9a9a8557567a51728bcc402c14adbc5fff9d5fdfef4e47224a1d214/sqlalchemy-2.1.10.tar.gz"
    sha256 "fea5643722303be9cd9a9bb18924fb451046522d3a83d9b1dea118411575b182"
  end

  resource "starlette" do
    url "https://files.pythonhosted.org/packages/91/87/250059077b15ef8892c054aa12a5cf4c7dc9e546c5d91bc07ccfb04c6e56/starlette-1.11.2.tar.gz"
    sha256 "1b1fea89bb142be4c71d5f5570ad4f113a418c5909c5bb351a69a041a4cd89dc"
  end

  resource "textual" do
    url "https://files.pythonhosted.org/packages/00/21/39a76b01bd5eea82a04baaca7580e105d8c59450df03998345bb2cfb307b/textual-8.2.8.tar.gz"
    sha256 "3f106a9fbc73e39dd266c9712432087de78a6d644084c7c241d6a25c3169115b"
  end

  resource "textual-plotext" do
    url "https://files.pythonhosted.org/packages/9a/b0/e4e0f38df057db778252db0dd2c08522d7222b8537b6a0181d797b9044bd/textual_plotext-1.0.1.tar.gz"
    sha256 "836f53a3316756609e194129a35c2875638e7958c261f541e0a794f7c98011be"
  end

  resource "tomlkit" do
    url "https://files.pythonhosted.org/packages/c9/85/4a7c68111c057a6498f5bc721ef93b388b420bb31d7020759f18a5f0c2ec/tomlkit-0.15.3.tar.gz"
    sha256 "b3c3020ec1a4bd469d12e31fb4da938e7f6ba758cdbec3fd9047db63120eaf81"
  end

  resource "trove-classifiers" do
    url "https://files.pythonhosted.org/packages/bf/93/af436dfaa845cab5d96f0adbc1e4f3730532d37fa249e4eb796fb1d7fc82/trove_classifiers-2026.9.21.13.tar.gz"
    sha256 "0a9ebc8d4e2f3e8a22848c5258033035bec17a3012ac3fea16dbaa764489eb71"
  end

  resource "tzdata" do
    url "https://files.pythonhosted.org/packages/7a/29/6a1391d31cd00ff9e927215a224a880e1e84e826b64ba80a499e51c074d8/tzdata-2026.6.tar.gz"
    sha256 "85d2cd9c09f81f0bb29db27759fc83af4f1e620efb814f8c5bf8b4cc4feece6d"
  end

  resource "uv-dynamic-versioning" do
    url "https://files.pythonhosted.org/packages/6f/c8/fa500ee29af69cfeeea5ff6d6597919f1989b2e3f1a236c3006bdb21d320/uv_dynamic_versioning-0.14.1.tar.gz"
    sha256 "8642db686ce5c50417035e7a257ac73b7e5c3a7a32c33e45bd7e36ba22eeb648"
  end

  resource "uvicorn" do
    url "https://files.pythonhosted.org/packages/2c/8f/89bff6f7703a2663a234374ee3ae9ec6b99815cb4cfbec2b9f78f781b749/uvicorn-0.58.0.tar.gz"
    sha256 "fa388b2da85283ab6fe2d656cff2c5e067c510b10db907ef71b5903deca4c62f"
  end

  resource "uvloop" do
    url "https://files.pythonhosted.org/packages/4f/07/10cae3b876535a0b9d7fedbafb15a25b3c076aad6908cf06810c9447c453/uvloop-0.24.0.tar.gz"
    sha256 "5249873ab53a31c2593c5edcfe0cbb334c733b3f15740e0b8576bb3b66c7ce3b"
  end

  resource "vcs-versioning" do
    url "https://files.pythonhosted.org/packages/ad/e7/2a691db7d076b75d099fdba1a14cd966931f2aeb591e77f6d22f15097326/vcs_versioning-2.6.0.tar.gz"
    sha256 "22e9159288e2d8bca2fa6f6c31c34c9c66aec157f60e9e526f5d160d2516d60f"
  end

  resource "watchfiles" do
    url "https://files.pythonhosted.org/packages/b3/68/e6aa0b77d217b31f8f486ec0cdfe5e00e6e38dc0be657e7d85819b9faf0a/watchfiles-1.3.0.tar.gz"
    sha256 "99aee4a07847c06820765fd7b1b49ceac4f3f711ccb7d104655a33231de1c207"
  end

  resource "websockets" do
    url "https://files.pythonhosted.org/packages/75/79/590c5f0cc7d1661195aeefccb0e342b79f4c77d368d526d028821a390332/websockets-17.4.tar.gz"
    sha256 "09d3939b70df0c8ad2da145ebd50978bccaee1d565e838b0e7921a34d38571eb"
  end

  resource "wheel" do
    url "https://files.pythonhosted.org/packages/d0/20/50ed6bdf27dec98b568a8ae25dc599f35baa3d9709f9e83fd1edb56b9a90/wheel-0.48.0.tar.gz"
    sha256 "94800765601e9171bf5d58d066e640662842bcedcbab982b2c90787a2c987322"
  end

  # The test starts taskdog-server and talks to it over a loopback HTTP socket.
  allow_network_access! :test

  def fetch
    # maturin/PyO3 run offline `cargo metadata`, which needs crates for all targets.
    resource("watchfiles").stage { system "cargo", "fetch", "--locked" }
  end

  def install
    # platformdirs only attaches an SBOM when python-sbom is available; skip that optional step.
    ENV["PYTHON_SBOM_DISABLE"] = "1"

    build_resources = %w[
      flit-core
      packaging
      pathspec
      pdm-backend
      poetry-core
      setuptools
      calver
      cython
      tomlkit
      trove-classifiers
      vcs-versioning
      wheel
      setuptools-scm
      pluggy
      hatchling
      hatch-fancy-pypi-readme
      hatch-vcs
      dunamai
      jinja2
      python-sbom-backend
      markupsafe
      uv-dynamic-versioning
    ]

    ENV.append_path "PYTHONPATH", formula_opt_prefix("maturin")/Language::Python.site_packages("python3.14")
    ENV["CARGO_NET_OFFLINE"] = "true"
    ENV["PYYAML_FORCE_LIBYAML"] = "1"

    venv = virtualenv_create(libexec, "python3.14")
    # httptools needs setuptools <=82.0.1. pip installs with --ignore-installed, so remove that version again.
    venv.pip_install resource("setuptools-for-httptools"), build_isolation: false
    venv.pip_install resource("httptools"), build_isolation: false
    system "python3.14", "-m", "pip", "--python=#{libexec}/bin/python", "uninstall", "--yes", "setuptools"
    build_resources.each do |name|
      venv.pip_install resource(name), build_isolation: false
    end
    installed_resources = build_resources + %w[httptools setuptools-for-httptools]
    venv.pip_install resources.reject { |r| installed_resources.include?(r.name) }, build_isolation: false
    venv.pip_install buildpath/"packages/taskdog-core", build_isolation: false
    venv.pip_install buildpath/"packages/taskdog-client", build_isolation: false
    venv.pip_install buildpath/"packages/taskdog-server", build_isolation: false
    venv.pip_install_and_link buildpath/"packages/taskdog-ui", build_isolation: false
    bin.install_symlink libexec/"bin/taskdog-server"

    generate_completions_from_executable(bin/"taskdog", shell_parameter_format: :click, shells: [:fish, :zsh])
  end

  service do
    run [opt_bin/"taskdog-server"]
    keep_alive true
  end

  test do
    system formula_opt_libexec("python@3.14")/"bin/python", "-m", "pip", "--python", libexec/"bin/python", "check"
    system libexec/"bin/python", "-c", <<~PYTHON
      import importlib.machinery
      import importlib.metadata
      import json
      import sys
      from pathlib import Path
      from time import monotonic
      import Cython.Plex.Scanners
      import pydantic_core
      from pydantic import BaseModel
      import watchfiles._rust_notify
      import yaml
      import yaml._yaml
      from taskdog.cli.commands.fix_times import ClearableDateTimeType, ClearableFloatType
      from taskdog.shared.click_types.field_list import FieldList

      for name in ("taskdog-core", "taskdog-client", "taskdog-server", "taskdog-ui"):
          assert importlib.metadata.version(name) == "#{version}"
      modules = (Cython.Plex.Scanners, pydantic_core._pydantic_core, watchfiles._rust_notify, yaml._yaml)
      for module in modules:
          assert any(module.__file__.endswith(suffix) for suffix in importlib.machinery.EXTENSION_SUFFIXES)
      class Task(BaseModel):
          priority: int
      assert Task(priority="10").model_dump() == {"priority": 10}
      data = {"tasks": ["Learn Taskdog"], "priority": 10}
      assert yaml.load(yaml.dump(data, Dumper=yaml.CSafeDumper), Loader=yaml.CSafeLoader) == data
      assert FieldList(valid_fields={"id", "name"}).convert("id,name", None, None) == ["id", "name"]
      assert ClearableDateTimeType().convert("", None, None) == "CLEAR"
      assert ClearableFloatType().convert("1.5", None, None) == 1.5
      watched = Path("watched").resolve()
      watched.mkdir()
      fixture = watched / "task.txt"
      fixture.write_text("pending")
      with watchfiles._rust_notify.RustNotify([str(watched)], False, False, 300, True, False) as watcher:
          assert repr(watcher).startswith("RustNotify(Recommended(")
          fixture.write_text("Learn Taskdog")
          if sys.platform == "darwin":
              # Exercise native lifecycle without requiring OS events in the macOS sandbox.
              watcher.close()
              assert repr(watcher) == "RustNotify(None)"
              try:
                  watcher.watch(100, 50, 1, None)
              except RuntimeError as error:
                  assert str(error) == "RustNotify watcher closed"
              else:
                  raise AssertionError("A closed native watcher accepted another watch")
          else:
              deadline = monotonic() + 5
              observed = set()
              while monotonic() < deadline:
                  remaining = max(1, int((deadline - monotonic()) * 1000))
                  changes = watcher.watch(100, 50, remaining, None)
                  if isinstance(changes, set):
                      observed.update(changes)
                      if any(Path(path).resolve() == fixture for _, path in observed):
                          break
              assert any(Path(path).resolve() == fixture for _, path in observed), observed
      print(json.dumps({module.__name__: module.__file__ for module in modules}))
    PYTHON

    port = free_port
    config_home = testpath/"config"
    data_home = testpath/"data"
    data_home.mkpath
    log_file = testpath/"taskdog-server.log"

    pid = spawn(
      {
        "XDG_CONFIG_HOME"              => config_home.to_s,
        "XDG_DATA_HOME"                => data_home.to_s,
        "XDG_STATE_HOME"               => (testpath/"state").to_s,
        "TASKDOG_AUTH_ENABLED"         => "false",
        "TASKDOG_STORAGE_BACKEND"      => "sqlite",
        "TASKDOG_STORAGE_DATABASE_URL" => "sqlite:///#{data_home}/tasks.db",
        "TASKDOG_REGION_COUNTRY"       => nil,
      },
      bin/"taskdog-server", "--host", "127.0.0.1", "--port", port.to_s,
      [:out, :err] => log_file.to_s
    )

    server_ready = false
    10.times do
      server_ready = quiet_system "curl", "-fsS", "--connect-timeout", "1", "--max-time", "1",
                                  "http://127.0.0.1:#{port}/health"
      break if server_ready

      sleep 1
    end

    assert server_ready, "taskdog-server failed to start: #{log_file.read}"
    assert_equal "ok", JSON.parse(shell_output("curl -fsS --max-time 2 http://127.0.0.1:#{port}/health")).fetch("status")

    with_env(
      "XDG_CONFIG_HOME"      => config_home.to_s,
      "XDG_DATA_HOME"        => data_home.to_s,
      "TASKDOG_API_BASE_URL" => "http://127.0.0.1:#{port}",
      "TASKDOG_API_KEY"      => nil,
    ) do
      assert_match version.to_s, shell_output("#{bin}/taskdog --version")
      assert_empty JSON.parse(shell_output("#{bin}/taskdog export --format json"))
      system bin/"taskdog", "add", "Learn Taskdog", "--priority", "10"
      tasks = JSON.parse(shell_output("#{bin}/taskdog export --format json --fields id,name,priority"))
      assert_equal 1, tasks.length
      task = tasks.fetch(0)
      assert_equal "Learn Taskdog", task.fetch("name")
      assert_equal 10, task.fetch("priority")
      system bin/"taskdog", "update", task.fetch("id").to_s, "--priority", "20"
      updated = JSON.parse(shell_output("#{bin}/taskdog export --format json --fields id,name,priority")).fetch(0)
      assert_equal task.merge("priority" => 20), updated
      system bin/"taskdog", "rm", task.fetch("id").to_s, "--hard"
      assert_empty JSON.parse(shell_output("#{bin}/taskdog export --format json --all"))
    end
  ensure
    if pid
      Process.kill("TERM", pid)
      Process.wait(pid)
    end
  end
end
