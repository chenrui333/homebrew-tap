class Memora < Formula
  include Language::Python::Virtualenv

  desc "Lightweight MCP server for semantic memory storage"
  homepage "https://github.com/agentic-mcp-tools/memora"
  # pip rejects the tag archive, because `.claude/skills/memora` links out of it, so `brew bump` needs the Git source.
  url "https://github.com/agentic-mcp-tools/memora.git",
      tag:      "v0.5.7.21",
      revision: "8689cc36d56157a35852a00dadc9f83230fb1e29"
  license "MIT"
  head "https://github.com/agentic-mcp-tools/memora.git", branch: "main"

  # Upstream also tags its API server, for example `memora-api-v1.0.1`.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "40c177af5c8b68a707a24ba224549faa3238e312fb8928b84732b61592ecddde"
    sha256 cellar: :any, arm64_tahoe:   "8d9595d876e6e49547b5b30eb70b44d29b88638f5bbfaf9386c5d7cdb4514d75"
    sha256 cellar: :any, arm64_sequoia: "f0f976f1e5bc3dc3f27809f8abb20bab1e94a1d2bd5cbbe5a919f1d26e49631e"
    sha256 cellar: :any, arm64_linux:   "d3760a0948403899377a702afd17ddfd2a3acd0e123d17e4cfd32b7bbfd6400e"
    sha256 cellar: :any, x86_64_linux:  "2734bde5a40144d4aaf563c874c4f3f00452ea0d7676487db50c91240cc8eaf5"
  end

  depends_on "maturin" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "certifi" => :no_linkage
  depends_on "cryptography" => :no_linkage
  depends_on "pillow" => :no_linkage
  depends_on "pydantic" => :no_linkage
  depends_on "python@3.14"
  depends_on "rpds-py" => :no_linkage

  pypi_packages exclude_packages: %w[certifi cryptography pillow pydantic rpds-py],
                extra_packages:   %w[
                  calver dunamai flit-core<4 hatch-fancy-pypi-readme hatch-vcs hatchling jinja2 markupsafe
                  packaging pathspec pluggy poetry-core python-sbom-backend setuptools setuptools-scm tomlkit
                  trove-classifiers uv-dynamic-versioning vcs-versioning wheel
                ]

  resource "anyio" do
    url "https://files.pythonhosted.org/packages/a1/98/7e457a3b014976887a050561955c0b76e1e7e2d6e27b78ecef2ef80518f2/anyio-4.16.0.tar.gz"
    sha256 "59bb03251907983d1603d27c3087ddb1e93299ea2163adcdba37899a4fb12ffb"
  end

  resource "attrs" do
    url "https://files.pythonhosted.org/packages/9a/8e/82a0fe20a541c03148528be8cac2408564a6c9a0cc7e9171802bc1d26985/attrs-26.1.0.tar.gz"
    sha256 "d03ceb89cb322a8fd706d4fb91940737b6642aa36998fe130a9bc96c985eff32"
  end

  resource "boto3" do
    url "https://files.pythonhosted.org/packages/c3/d0/c29821a6eef35c87803e4932df3d7f10865933a15b3abdf1ff1d5aa80209/boto3-1.45.8.tar.gz"
    sha256 "0e86307c47e7306b8625554d3c611e5a13024864c7bca670dd25211f20977b22"
  end

  resource "botocore" do
    url "https://files.pythonhosted.org/packages/01/7a/5d948bf99a02c7a0a0642b8d57c797dbf356c14e5621cba81e66f1b141df/botocore-1.45.8.tar.gz"
    sha256 "af24fc2f48b7219ebf327d277c0f1be9bced28151f8a3635e98a5c3c8f4f48b6"
  end

  resource "calver" do
    url "https://files.pythonhosted.org/packages/4a/96/0c57e3e228ffc54074867406b659b197678674f1f0bf600d114965289834/calver-2025.10.20.tar.gz"
    sha256 "c98b376c2424642224d456b2f70c51402343e008c63d204634665e1a2a2835f5"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "dunamai" do
    url "https://files.pythonhosted.org/packages/18/82/51a4e2ed9a7fef19888e5e0ba9a493c8f1878ab89b10b05cc9564b4f5df8/dunamai-1.26.5.tar.gz"
    sha256 "b1435d8d2b0aceef240cde8e8f6ba910e85b1aa0e22fa9e21454d2d22fb0a89c"
  end

  resource "filelock" do
    url "https://files.pythonhosted.org/packages/fd/31/6a97257d2f6c287adae314ac5cdaf20fd89d700497daacbb16b9fa415b73/filelock-4.7.0.tar.gz"
    sha256 "e8bd243a446fc6d5b72beaf66ea9c8fe861b9c9282cd22866c41e9899182c076"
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

  resource "httpcore" do
    url "https://files.pythonhosted.org/packages/06/94/82699a10bca87a5556c9c59b5963f2d039dbd239f25bc2a63907a05a14cb/httpcore-1.0.9.tar.gz"
    sha256 "6e34463af53fd2ab5d807f399a9b45ea31c3dfa2276f15a2c3f00afff6e176e8"
  end

  resource "httpcore2" do
    url "https://files.pythonhosted.org/packages/b0/7d/326e14a6cefea596280dabd176cdd5c3dc81eb26e5df68105b74c6015661/httpcore2-2.18.2.tar.gz"
    sha256 "a794e9d7aecebfa87b67cb0d1b4db07eb307ffb7775c6c95c7f9de2e7b1c791d"
  end

  resource "httpx" do
    url "https://files.pythonhosted.org/packages/9a/d5/b4d2c4d397b7c0222635cd069098f232fb5cba31f6749e77b339e263b52c/httpx-0.29.0.tar.gz"
    sha256 "700928ee6c1f4213795e67c47eba8f8553639069fea89199f71d654e38edc593"
  end

  resource "httpx-sse" do
    url "https://files.pythonhosted.org/packages/0f/4c/751061ffa58615a32c31b2d82e8482be8dd4a89154f003147acee90f2be9/httpx_sse-0.4.3.tar.gz"
    sha256 "9b1ed0127459a66014aec3c56bebd93da3c1bc8bb6618c8082039a44889a755d"
  end

  resource "httpx2" do
    url "https://files.pythonhosted.org/packages/87/14/df83a1a4c537d28c33ad5aaa023e3bfb8d30ba362b11786c13e3424dcf82/httpx2-2.18.2.tar.gz"
    sha256 "2efbda213d2f2d3dc92516b7269b18f038fde2abdaaec9a57f14fa169fee22db"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/f4/93/83426e4c44739bb1a111a50d9bbb4a6153da9626b0a662a5abf646d95a02/idna-3.22.tar.gz"
    sha256 "136575f565152762663bf6bd8c7f11b78fc2e31c9b7bc2305c5a7bc61b7788ed"
  end

  resource "jinja2" do
    url "https://files.pythonhosted.org/packages/df/bf/f7da0350254c0ed7c72f3e33cef02e048281fec7ecec5f032d4aac52226b/jinja2-3.1.6.tar.gz"
    sha256 "0137fb05990d35f1275a587e9aee6d56da821fc83491a0fb838183be43f66d6d"
  end

  resource "jiter" do
    url "https://files.pythonhosted.org/packages/9a/20/8c1f26cf52b727ffa85be9d914f43ddc99c9480a92730590e558968ce637/jiter-0.21.0.tar.gz"
    sha256 "7c16b3907517644790b72a5c1616096caf355a018ef4431273b15493ce0b1eb8"
  end

  resource "jmespath" do
    url "https://files.pythonhosted.org/packages/d3/59/322338183ecda247fb5d1763a6cbe46eff7222eaeebafd9fa65d4bf5cb11/jmespath-1.1.0.tar.gz"
    sha256 "472c87d80f36026ae83c6ddd0f1d05d4e510134ed462851fd5f754c8c3cbb88d"
  end

  resource "jsonschema" do
    url "https://files.pythonhosted.org/packages/b3/fc/e067678238fa451312d4c62bf6e6cf5ec56375422aee02f9cb5f909b3047/jsonschema-4.26.0.tar.gz"
    sha256 "0c26707e2efad8aa1bfc5b7ce170f3fccc2e4918ff85989ba9ffa9facb2be326"
  end

  resource "jsonschema-specifications" do
    url "https://files.pythonhosted.org/packages/19/74/a633ee74eb36c44aa6d1095e7cc5569bebf04342ee146178e2d36600708b/jsonschema_specifications-2025.9.1.tar.gz"
    sha256 "b540987f239e745613c7a9176f3edb72b832a4ac465cf02712288397832b5e8d"
  end

  resource "markupsafe" do
    url "https://files.pythonhosted.org/packages/38/9b/e422a865e1d5d57d0e509b4e0bf1c1a70a7f6382c29a5aa428df994c8bc8/markupsafe-3.0.4.tar.gz"
    sha256 "2e9ad7dd851bf45fab9f75cbff4cb493fee9979e8d8c7c9c3ee119022518edd6"
  end

  resource "mcp" do
    url "https://files.pythonhosted.org/packages/27/3c/347cf965d313f5d41764e7d46bea6ffe7d9ef13b983cc429b0340962a082/mcp-1.27.2.tar.gz"
    sha256 "8e02db104096d1c25b28e64bde29a5c32b31bc241710213e12fd4d84985bdfef"
  end

  resource "openai" do
    url "https://files.pythonhosted.org/packages/b5/6e/ef3676470109552dd10d01c767ac68cb1cdcf8cef4c0ec08509b9920d43c/openai-3.76.1.tar.gz"
    sha256 "04d08c01d7ed55cee7adb92476b4832f17f153e361acd8c7beb7f719cde89201"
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

  resource "pydantic-settings" do
    url "https://files.pythonhosted.org/packages/5b/4f/bc9ffaa137ad0f0b0391632531e089cb0a6cfc879d7ef3185cfc00af60ab/pydantic_settings-2.16.4.tar.gz"
    sha256 "673acf91cd87e608bdebb9fe45796ba643714357299f9484642d5601b145b508"
  end

  resource "pyjwt" do
    url "https://files.pythonhosted.org/packages/43/ea/5194e52748b0da83d71e082d75496eaec6e58f419f5e184786ded517e6a9/pyjwt-2.15.1.tar.gz"
    sha256 "4f259e80cdfb6b3fc18a7de51fd1ef9ec79652f25019bae68975ca2468a34df8"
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

  resource "referencing" do
    url "https://files.pythonhosted.org/packages/22/f5/df4e9027acead3ecc63e50fe1e36aca1523e1719559c499951bb4b53188f/referencing-0.37.0.tar.gz"
    sha256 "44aefc3142c5b842538163acb373e24cce6632bd54bdb01b21ad5863489f50d8"
  end

  resource "s3transfer" do
    url "https://files.pythonhosted.org/packages/47/f9/03a60ad391a66115dd45ffc4b34195d472db5722918aef9e097714fa05e4/s3transfer-0.19.5.tar.gz"
    sha256 "7678443a7355e24cf8ccd23626211aa95080518465c5a89e8b2e74e3989e40bb"
  end

  resource "setuptools" do
    url "https://files.pythonhosted.org/packages/70/b3/c19426f783614d625699a4b247faf628ea9ab1db228674491767b417f9e1/setuptools-84.2.1.tar.gz"
    sha256 "3ff8b3b5492a0aa66960f4419365a86b84e013070d4313e4d4a6894f5d64d6bc"
  end

  resource "setuptools-scm" do
    url "https://files.pythonhosted.org/packages/85/d8/fc143f88819ccf10ba2388ba86732ee2de193e578234e25a783f6cc14bf7/setuptools_scm-10.3.4.tar.gz"
    sha256 "a69f28bfc245608781205e912faae437c2b2165773afa4e7b979d77447a69dd2"
  end

  resource "sniffio" do
    url "https://files.pythonhosted.org/packages/a2/87/a6771e1546d97e7e041b6ae58d80074f81b7d5121207425c964ddf5cfdbd/sniffio-1.3.1.tar.gz"
    sha256 "f4324edc670a0f49750a81b895f35c3adb843cca46f0530f79fc1babb23789dc"
  end

  resource "sse-starlette" do
    url "https://files.pythonhosted.org/packages/cf/da/71994d1a28a031c9b295196317ce1131c0c2f6e015ecfff7f2613cd33793/sse_starlette-4.0.2.tar.gz"
    sha256 "525f5965119cfe176966e305a54cd21ffe804df812e8d77263626c4e15859cc5"
  end

  resource "starlette" do
    url "https://files.pythonhosted.org/packages/91/87/250059077b15ef8892c054aa12a5cf4c7dc9e546c5d91bc07ccfb04c6e56/starlette-1.11.2.tar.gz"
    sha256 "1b1fea89bb142be4c71d5f5570ad4f113a418c5909c5bb351a69a041a4cd89dc"
  end

  resource "tomlkit" do
    url "https://files.pythonhosted.org/packages/c9/85/4a7c68111c057a6498f5bc721ef93b388b420bb31d7020759f18a5f0c2ec/tomlkit-0.15.3.tar.gz"
    sha256 "b3c3020ec1a4bd469d12e31fb4da938e7f6ba758cdbec3fd9047db63120eaf81"
  end

  resource "trove-classifiers" do
    url "https://files.pythonhosted.org/packages/bf/93/af436dfaa845cab5d96f0adbc1e4f3730532d37fa249e4eb796fb1d7fc82/trove_classifiers-2026.9.21.13.tar.gz"
    sha256 "0a9ebc8d4e2f3e8a22848c5258033035bec17a3012ac3fea16dbaa764489eb71"
  end

  resource "truststore" do
    url "https://files.pythonhosted.org/packages/ee/9f/c5201d42a484c061e528825fc8e2d565f5abd50a4ced6fb7d29c4ec99b2b/truststore-0.10.5.tar.gz"
    sha256 "30d36967ccaded5cbb38d602c433f53600036c79d502f4533a49b60a03bbefcd"
  end

  resource "tzdata" do
    url "https://files.pythonhosted.org/packages/7a/29/6a1391d31cd00ff9e927215a224a880e1e84e826b64ba80a499e51c074d8/tzdata-2026.6.tar.gz"
    sha256 "85d2cd9c09f81f0bb29db27759fc83af4f1e620efb814f8c5bf8b4cc4feece6d"
  end

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/d4/a4/bbf89623456fed491a6620fb1983795ae40d3bdd29baa3816895f4047240/urllib3-2.8.1.tar.gz"
    sha256 "e7d3300530d62cdca7358781619e2d9ec169098e948ec0a2c5bef45b652f6b95"
  end

  resource "uv-dynamic-versioning" do
    url "https://files.pythonhosted.org/packages/6f/c8/fa500ee29af69cfeeea5ff6d6597919f1989b2e3f1a236c3006bdb21d320/uv_dynamic_versioning-0.14.1.tar.gz"
    sha256 "8642db686ce5c50417035e7a257ac73b7e5c3a7a32c33e45bd7e36ba22eeb648"
  end

  resource "uvicorn" do
    url "https://files.pythonhosted.org/packages/2c/8f/89bff6f7703a2663a234374ee3ae9ec6b99815cb4cfbec2b9f78f781b749/uvicorn-0.58.0.tar.gz"
    sha256 "fa388b2da85283ab6fe2d656cff2c5e067c510b10db907ef71b5903deca4c62f"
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
    # jiter's sdist lock file still lists workspace members that are not shipped.
    resource("jiter").stage { system "cargo", "fetch" }
  end

  def install
    # platformdirs only attaches an SBOM when python-sbom is available; skip that optional step.
    ENV["PYTHON_SBOM_DISABLE"] = "1"

    build_resources = %w[
      flit-core
      jinja2
      packaging
      pathspec
      poetry-core
      dunamai
      setuptools
      calver
      markupsafe
      tomlkit
      trove-classifiers
      vcs-versioning
      setuptools-scm
      pluggy
      hatchling
      hatch-fancy-pypi-readme
      hatch-vcs
      uv-dynamic-versioning
      wheel
      python-sbom-backend
    ]

    ENV.append_path "PYTHONPATH", formula_opt_prefix("maturin")/Language::Python.site_packages("python3.14")
    ENV["CARGO_NET_OFFLINE"] = "true"

    venv = virtualenv_create(libexec, "python3.14")
    build_resources.each do |name|
      venv.pip_install resource(name), build_isolation: false
    end
    venv.pip_install resources.reject { |r| build_resources.include?(r.name) }, build_isolation: false
    venv.pip_install_and_link buildpath, build_isolation: false
  end

  test do
    require "json"
    require "open3"
    require "timeout"

    # Stop the package's import-time upward search before it can read a user's .mcp.json.
    (testpath/".mcp.json").write "{}"

    python = libexec/"bin/python"
    offline_env = {
      "PATH"                     => ENV.fetch("PATH"),
      "HOME"                     => Dir.home,
      "MEMORA_DB_PATH"           => (testpath/"memories.db").to_s,
      "MEMORA_STORAGE_URI"       => "file://#{testpath}/memories.db",
      "PYTHONNOUSERSITE"         => "1",
      "PYDANTIC_DISABLE_PLUGINS" => "__all__",
      "XDG_CACHE_HOME"           => (testpath/"cache").to_s,
      "XDG_CONFIG_HOME"          => (testpath/"config").to_s,
      "XDG_DATA_HOME"            => (testpath/"data").to_s,
      "XDG_STATE_HOME"           => (testpath/"state").to_s,
    }
    # --version answers without starting either server.
    output, status = Open3.capture2(offline_env, bin/"memora-server", "--version",
                                   chdir: testpath, unsetenv_others: true)
    assert status.success?
    assert_match version.to_s, output

    output, status = Open3.capture2(offline_env, bin/"memora-server", "info",
                                   chdir: testpath, unsetenv_others: true)
    assert status.success?
    info = JSON.parse(output)
    assert_equal "local_sqlite", info.fetch("backend_type")
    assert_equal (testpath/"memories.db").to_s, info.fetch("db_path")

    (testpath/"offline.py").write <<~PYTHON
      import importlib
      import importlib.machinery
      import io
      import json
      import os
      from importlib import metadata, resources
      from pathlib import Path

      from cryptography.hazmat.primitives.ciphers.aead import AESGCM
      from jiter import from_json
      from markupsafe import escape
      from PIL import Image
      from pydantic import BaseModel, ValidationError
      from rpds import HashTrieMap

      from memora.backends import LocalSQLiteBackend
      from memora.graph.data import _INVALID_LIMIT, parse_graph_limit_value
      from memora.schema import connect

      assert metadata.version("memora-mcp") == "#{version}"
      for name in (
          "cryptography.hazmat.bindings._rust", "pydantic_core._pydantic_core",
          "rpds.rpds", "PIL._imaging", "jiter.jiter", "markupsafe._speedups",
      ):
          module = importlib.import_module(name)
          assert any(module.__file__.endswith(s) for s in importlib.machinery.EXTENSION_SUFFIXES), name
      assert from_json(b'{"answer":42}') == {"answer": 42}
      assert str(escape("<owned>")) == "&lt;owned&gt;"
      original = HashTrieMap({"answer": 41})
      assert original.insert("answer", 42)["answer"] == 42
      assert original["answer"] == 41
      cipher = AESGCM(bytes(range(32)))
      nonce = bytes(range(12))
      ciphertext = cipher.encrypt(nonce, b"owned fixture", None)
      assert cipher.decrypt(nonce, ciphertext, None) == b"owned fixture"
      image_bytes = io.BytesIO()
      Image.new("RGB", (2, 3), (12, 34, 56)).save(image_bytes, format="PNG")
      image_bytes.seek(0)
      with Image.open(image_bytes) as image:
          image.load()
          assert image.size == (2, 3) and image.getpixel((1, 2)) == (12, 34, 56)

      class Fixture(BaseModel):
          count: int

      assert Fixture.model_validate({"count": "3"}).count == 3
      try:
          Fixture.model_validate({"count": "invalid"})
      except ValidationError:
          pass
      else:
          raise AssertionError("invalid integer accepted")

      db = Path(os.environ["MEMORA_DB_PATH"])
      connection = connect(LocalSQLiteBackend(db))
      try:
          assert connection.execute("SELECT count(*) FROM memories").fetchone()[0] == 0
          connection.execute("CREATE TABLE homebrew_fixture (payload TEXT NOT NULL)")
          payload = {"owned": [1, 2, 3]}
          connection.execute("INSERT INTO homebrew_fixture VALUES (?)", (json.dumps(payload),))
          assert json.loads(connection.execute("SELECT payload FROM homebrew_fixture").fetchone()[0]) == payload
          connection.commit()
      finally:
          connection.close()
      assert parse_graph_limit_value(" 42 ") == 42
      assert parse_graph_limit_value("-1") is _INVALID_LIMIT
      for asset in ("index.html", "_graph_limit.mjs"):
          assert resources.files("memora.graph").joinpath(asset).is_file(), asset
    PYTHON
    output, status = Open3.capture2(offline_env, python, testpath/"offline.py",
                                   chdir: testpath, unsetenv_others: true)
    assert status.success?, output
    system "python3.14", "-m", "pip", "--python=#{python}", "check"

    # Do not start the default graph listener or invoke any registered tool.
    Open3.popen2(offline_env, bin/"memora-server", "--transport", "stdio", "--no-graph",
                chdir: testpath, unsetenv_others: true) do |input, output, process|
      Timeout.timeout(60) do
        read_response = lambda do
          loop do
            line = output.gets
            raise "memora-server exited before responding" unless line

            begin
              break JSON.parse(line)
            rescue JSON::ParserError
              next
            end
          end
        end

        input.puts JSON.generate(jsonrpc: "2.0", id: 1, method: "initialize", params: {
          protocolVersion: "2025-06-18", capabilities: {}, clientInfo: { name: "Homebrew", version: "1.0" }
        })
        response = read_response.call
        assert_equal 1, response.fetch("id")
        assert_nil response["error"]
        assert_equal "Memory MCP Server", response.dig("result", "serverInfo", "name")

        input.puts JSON.generate(jsonrpc: "2.0", method: "notifications/initialized", params: {})
        input.puts JSON.generate(jsonrpc: "2.0", id: 2, method: "tools/list", params: {})
        response = read_response.call
        assert_equal 2, response.fetch("id")
        assert_nil response["error"]
        assert_includes response.dig("result", "tools").map { |tool| tool["name"] }, "memory_create"
      end
    ensure
      input.close unless input.closed?
      Process.kill("TERM", process.pid) if process.alive?
      Process.kill("KILL", process.pid) unless process.join(5)
    end
  end
end
