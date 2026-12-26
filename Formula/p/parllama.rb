class Parllama < Formula
  include Language::Python::Virtualenv

  desc "Terminal UI for Ollama and other LLM providers"
  homepage "https://github.com/paulrobello/parllama"
  url "https://github.com/paulrobello/parllama/archive/refs/tags/v0.10.1.tar.gz"
  sha256 "e54804ffb8b15b877ac7906e5fdbacdfa489680928f6096f23fd6ac1f0e246a9"
  license "MIT"
  head "https://github.com/paulrobello/parllama.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "75f9b9528492cf6b617fcdf9edced7cf9d5456f2d7a879a0bb938a10f377fbb8"
    sha256 cellar: :any, arm64_tahoe:   "f30360172445ac4256cbf3724c2e683302e82f35c98a00ffb5e83da493e88040"
    sha256 cellar: :any, arm64_sequoia: "b5e1c300eb51e44f2a0a86831cd90929911ade74b58935bd759b73500b955081"
    sha256 cellar: :any, arm64_linux:   "2d94f0b8982d83b46ee61ef2af4fe3161f1db8c4af57cbcf9650de6caba3a835"
    sha256 cellar: :any, x86_64_linux:  "7a2e304ba3f6e6c07d9f9be4202ace317517f405904583a2f7b77bf0022eb020"
  end

  depends_on "cmake" => :build # for aws-lc-sys
  depends_on "cython" => :build
  depends_on "maturin" => :build
  depends_on "pkgconf" => :build
  depends_on "python-setuptools" => :build
  depends_on "rust" => :build
  depends_on "certifi" => :no_linkage
  depends_on "cffi" => :no_linkage
  depends_on "cryptography" => :no_linkage
  depends_on "libyaml"
  depends_on "pillow" => :no_linkage
  depends_on "pydantic" => :no_linkage
  depends_on "python@3.15"
  depends_on "rpds-py" => :no_linkage

  on_linux do
    resource "jeepney" do
      url "https://files.pythonhosted.org/packages/7b/6f/357efd7602486741aa73ffc0617fb310a29b588ed0fd69c2399acbb85b0c/jeepney-0.9.0.tar.gz"
      sha256 "cf0e9e845622b81e4a28df94c40345400256ec608d0e55bb8a3feaa9163f5732"
    end

    resource "secretstorage" do
      url "https://files.pythonhosted.org/packages/1c/03/e834bcd866f2f8a49a85eaff47340affa3bfa391ee9912a952a1faa68c7b/secretstorage-3.5.0.tar.gz"
      sha256 "f04b8e4689cbce351744d5537bf6b1329c6fc68f91fa666f60a380edddcd11be"
    end
  end

  # par-ai-core uses langchain-google-community (and with it the gRPC stack) only for web search, which parllama
  # never calls; Gemini uses google-genai. huggingface-hub downloads over HTTP when the optional hf-xet is missing.
  # The updater also drops everything the excluded packages depend on, so shared dependencies are listed as extras.
  # TODO: unpin more-itertools once the other packages build with flit-core 4, which newer releases require.
  pypi_packages exclude_packages: %w[
                  certifi cffi cryptography numpy pillow pydantic pydantic-core rpds-py setuptools
                  google-api-core google-api-python-client google-auth-httplib2 google-cloud-core
                  google-cloud-modelarmor googleapis-common-protos grpcio grpcio-status hf-xet httplib2
                  langchain-google-community proto-plus protobuf pyparsing uritemplate
                ],
                extra_packages:   %w[
                  aiohappyeyeballs aiohttp aiosignal anyio attrs calver charset-normalizer coherent-licensed distro
                  dunamai expandvars flit-core frozenlist google-auth h11 hatch-fancy-pypi-readme hatch-vcs
                  hatchling httpcore httpcore2 httpx httpx2 idna jsonpatch jsonpointer langchain langchain-core
                  langchain-protocol langgraph langgraph-checkpoint langgraph-prebuilt langgraph-sdk langsmith
                  meteorjson more-itertools==10.8.0 multidict opentelemetry-api ormsgpack packaging pathspec
                  pkgconfig pluggy poetry-core propcache pyasn1 pyasn1-modules python-sbom-backend pyyaml requests
                  requests-toolbelt semantic-version setuptools-rust setuptools-scm sniffio tenacity tomlkit
                  trove-classifiers truststore urllib3 uuid-utils uv-dynamic-versioning vcs-versioning websockets
                  xxhash yarl zstandard
                ]

  resource "aiohappyeyeballs" do
    url "https://files.pythonhosted.org/packages/ce/f4/eec0465c2f67b2664688d0240b3212d5196fd89e741df67ddb81f8d35658/aiohappyeyeballs-2.7.1.tar.gz"
    sha256 "065665c041c42a5938ed220bdcd7230f22527fbec085e1853d2402c8a3615d9d"
  end

  resource "aiohttp" do
    url "https://files.pythonhosted.org/packages/6c/4c/bdccd81e9ee225b69c60e7766c9a5b05364f118f4d383713b89a682d772d/aiohttp-3.14.5.tar.gz"
    sha256 "5558a7f5a05af9ecf744af91e5baefc436f93c9333e656c27ec253f9a6bbe178"
  end

  resource "aiosignal" do
    url "https://files.pythonhosted.org/packages/61/62/06741b579156360248d1ec624842ad0edf697050bbaf7c3e46394e106ad1/aiosignal-1.4.0.tar.gz"
    sha256 "f47eecd9468083c2029cc99945502cb7708b082c232f9aca65da147157b251c7"
  end

  resource "anthropic" do
    url "https://files.pythonhosted.org/packages/31/94/a4b57d2f5cf40b4c63b06320da3e382cd7c663b1ebcbdc572916ee46b5cb/anthropic-2.25.0.tar.gz"
    sha256 "9e0c638dd9a94676220197762e23d85757c2e176e58100b8a3d46d1e99dcd6b5"
  end

  resource "anyio" do
    url "https://files.pythonhosted.org/packages/a1/98/7e457a3b014976887a050561955c0b76e1e7e2d6e27b78ecef2ef80518f2/anyio-4.16.0.tar.gz"
    sha256 "59bb03251907983d1603d27c3087ddb1e93299ea2163adcdba37899a4fb12ffb"
  end

  resource "attrs" do
    url "https://files.pythonhosted.org/packages/9a/8e/82a0fe20a541c03148528be8cac2408564a6c9a0cc7e9171802bc1d26985/attrs-26.1.0.tar.gz"
    sha256 "d03ceb89cb322a8fd706d4fb91940737b6642aa36998fe130a9bc96c985eff32"
  end

  resource "beautifulsoup4" do
    url "https://files.pythonhosted.org/packages/43/65/318323f98dbee45d42dff61d8f047181bc6f2268a9068cfad035a46be5af/beautifulsoup4-4.15.0.tar.gz"
    sha256 "288e3ca7d54b06f2ac191970bc275c1939cb46d450b255bf6718b04aa37ab4f7"
  end

  resource "boto3" do
    url "https://files.pythonhosted.org/packages/c3/d0/c29821a6eef35c87803e4932df3d7f10865933a15b3abdf1ff1d5aa80209/boto3-1.45.8.tar.gz"
    sha256 "0e86307c47e7306b8625554d3c611e5a13024864c7bca670dd25211f20977b22"
  end

  resource "botocore" do
    url "https://files.pythonhosted.org/packages/01/7a/5d948bf99a02c7a0a0642b8d57c797dbf356c14e5621cba81e66f1b141df/botocore-1.45.8.tar.gz"
    sha256 "af24fc2f48b7219ebf327d277c0f1be9bced28151f8a3635e98a5c3c8f4f48b6"
  end

  resource "cachetools" do
    url "https://files.pythonhosted.org/packages/de/12/a6bf1b67246d4f4b6350a357be9516b48edbd6d566387b1ae86f0a563a20/cachetools-7.3.6.tar.gz"
    sha256 "19ffdb620f3bca019c2d504537644053200307889a2da225ce7bc1ab769ab309"
  end

  resource "calver" do
    url "https://files.pythonhosted.org/packages/4a/96/0c57e3e228ffc54074867406b659b197678674f1f0bf600d114965289834/calver-2025.10.20.tar.gz"
    sha256 "c98b376c2424642224d456b2f70c51402343e008c63d204634665e1a2a2835f5"
  end

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "clipman" do
    url "https://files.pythonhosted.org/packages/0e/a5/ca13f5e436b5eb968c41165d3adc4c5c7146f11ace92ef830ec7618f9884/clipman-3.3.3.tar.gz"
    sha256 "80341d718ef3e5344001167e50173b2946516f8970b9180335d2de95d57f403c"
  end

  resource "coherent-licensed" do
    url "https://files.pythonhosted.org/packages/cd/e9/63d2dcccb5496cc99d96f29a8a5f3e2c6ed0bba7fedb840862f92816ee17/coherent_licensed-0.5.2.tar.gz"
    sha256 "d8071403ce742d3ac3592ddc4fb7057a46caffb415b928b4d52802e5f208416d"
  end

  resource "dbus-next" do
    url "https://files.pythonhosted.org/packages/ce/45/6a40fbe886d60a8c26f480e7d12535502b5ba123814b3b9a0b002ebca198/dbus_next-0.2.3.tar.gz"
    sha256 "f4eae26909332ada528c0a3549dda8d4f088f9b365153952a408e28023a626a5"
  end

  resource "distro" do
    url "https://files.pythonhosted.org/packages/fc/f8/98eea607f65de6527f8a2e8885fc8015d3e6f5775df186e443e0964a11c3/distro-1.9.0.tar.gz"
    sha256 "2fa77c6fd8940f116ee1d6b94a2f90b13b5ea8d019b98bc8bafdcabcdd9bdbed"
  end

  resource "docker" do
    url "https://files.pythonhosted.org/packages/88/7f/731ff914b0255d3d065f45fd4e626d4b8c95dbcbaada049f337a6ac16410/docker-7.2.0.tar.gz"
    sha256 "cebb93773d334f778e023a7ee352a8d6e13ab1bd3b863a4d4a59dec897df43ac"
  end

  resource "docstring-parser" do
    url "https://files.pythonhosted.org/packages/e0/4d/f332313098c1de1b2d2ff91cf2674415cc7cddab2ca1b01ae29774bd5fdf/docstring_parser-0.18.0.tar.gz"
    sha256 "292510982205c12b1248696f44959db3cdd1740237a968ea1e2e7a900eeb2015"
  end

  resource "dunamai" do
    url "https://files.pythonhosted.org/packages/18/82/51a4e2ed9a7fef19888e5e0ba9a493c8f1878ab89b10b05cc9564b4f5df8/dunamai-1.26.5.tar.gz"
    sha256 "b1435d8d2b0aceef240cde8e8f6ba910e85b1aa0e22fa9e21454d2d22fb0a89c"
  end

  resource "expandvars" do
    url "https://files.pythonhosted.org/packages/9c/64/a9d8ea289d663a44b346203a24bf798507463db1e76679eaa72ee6de1c7a/expandvars-1.1.2.tar.gz"
    sha256 "6c5822b7b756a99a356b915dd1267f52ab8a4efaa135963bd7f4bd5d368f71d7"
  end

  resource "filelock" do
    url "https://files.pythonhosted.org/packages/fd/31/6a97257d2f6c287adae314ac5cdaf20fd89d700497daacbb16b9fa415b73/filelock-4.7.0.tar.gz"
    sha256 "e8bd243a446fc6d5b72beaf66ea9c8fe861b9c9282cd22866c41e9899182c076"
  end

  resource "filetype" do
    url "https://files.pythonhosted.org/packages/bb/29/745f7d30d47fe0f251d3ad3dc2978a23141917661998763bebb6da007eb1/filetype-1.2.0.tar.gz"
    sha256 "66b56cd6474bf41d8c54660347d37afcc3f7d1970648de365c102ef77548aadb"
  end

  resource "flit-core" do
    url "https://files.pythonhosted.org/packages/69/59/b6fc2188dfc7ea4f936cd12b49d707f66a1cb7a1d2c16172963534db741b/flit_core-3.12.0.tar.gz"
    sha256 "18f63100d6f94385c6ed57a72073443e1a71a4acb4339491615d0f16d6ff01b2"
  end

  resource "frozenlist" do
    url "https://files.pythonhosted.org/packages/2d/f5/c831fac6cc817d26fd54c7eaccd04ef7e0288806943f7cc5bbf69f3ac1f0/frozenlist-1.8.0.tar.gz"
    sha256 "3ede829ed8d842f6cd48fc7081d7a41001a56f1f38603f9d49bf3020d59a31ad"
  end

  resource "fsspec" do
    url "https://files.pythonhosted.org/packages/77/cd/9be253869fc42e764de7f3dedd6969af7d44ff9c3375214a3442a6f3fc08/fsspec-2026.9.0.tar.gz"
    sha256 "0f08147951c8cb31d844c3547d631053b127863b60be04cf06e121333ee0e2fe"
  end

  resource "google-auth" do
    url "https://files.pythonhosted.org/packages/26/2b/92aed12f9db3d91370db1d0b6245f13a98154a1606080fdf97c6cdca41dc/google_auth-2.63.7.tar.gz"
    sha256 "98b2b03bdd951e643512e34d3da528c1a7af85d4d2fead61512c3f5a89a3b944"
  end

  resource "google-genai" do
    url "https://files.pythonhosted.org/packages/8c/47/e6300a3eacb9fe8bae0e275f588feeee9437975e6287e6cc3443a8c1b95b/google_genai-3.12.0.tar.gz"
    sha256 "e233c0abebb06674a3f6f93ba1c98c6886f98b515e68b254a3f5a7d71962dd78"
  end

  resource "groq" do
    url "https://files.pythonhosted.org/packages/0c/c1/20cb719bc21aa22df185c4aa60abc17680d7067d41fe0ca3fda98b75822b/groq-1.7.0.tar.gz"
    sha256 "d582dbb3f071b92ca339baba83af9f57ba6f46a51c34b04565d7cb9badb2785b"
  end

  resource "h11" do
    url "https://files.pythonhosted.org/packages/01/ee/02a2c011bdab74c6fb3c75474d40b3052059d95df7e73351460c8588d963/h11-0.16.0.tar.gz"
    sha256 "4e35b956cf45792e4caa5885e69fba00bdbc6ffafbfa020300e549b208ee5ff1"
  end

  resource "h2" do
    url "https://files.pythonhosted.org/packages/e7/85/7c366e69d84c17bb778fe41419e1fbcce3033d5b7ce29bbffff0a98b859f/h2-4.4.1.tar.gz"
    sha256 "4e866ffb1a869ae14dd9b5e6beb5c24a13da0495ad72b65925ded182521c1516"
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

  resource "hpack" do
    url "https://files.pythonhosted.org/packages/26/5b/fcabf6028144a8723726318b07a32c2f3314acdff6265743cf08a344b18e/hpack-4.2.0.tar.gz"
    sha256 "0895cfa3b5531fc65fe439c05eb65144f123bf7a394fcaa56aa423548d8e45c0"
  end

  resource "html2text" do
    url "https://files.pythonhosted.org/packages/f8/27/e158d86ba1e82967cc2f790b0cb02030d4a8bef58e0c79a8590e9678107f/html2text-2025.4.15.tar.gz"
    sha256 "948a645f8f0bc3abe7fd587019a2197a12436cd73d0d4908af95bfc8da337588"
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

  resource "httpx2" do
    url "https://files.pythonhosted.org/packages/87/14/df83a1a4c537d28c33ad5aaa023e3bfb8d30ba362b11786c13e3424dcf82/httpx2-2.18.2.tar.gz"
    sha256 "2efbda213d2f2d3dc92516b7269b18f038fde2abdaaec9a57f14fa169fee22db"
  end

  resource "huggingface-hub" do
    url "https://files.pythonhosted.org/packages/6a/8f/690d128b12a6b6fca6d296e503808bbcf39112ca89f374d524dfa186992e/huggingface_hub-2.8.0.tar.gz"
    sha256 "4c14389247457225fa4f2eddbf59d39ec7fa5dcaec3d5d3aa641df19f443fa3e"
  end

  resource "humanize" do
    url "https://files.pythonhosted.org/packages/d0/a7/5391f6db94bf16289ca63ce2632eef2eba7b9991e701016ac66f04539d47/humanize-4.17.0.tar.gz"
    sha256 "1d6a36c453dbfbb3f0b34601d2e0b4ce5d48d780305cd45714843f0068fde6ac"
  end

  resource "hyperframe" do
    url "https://files.pythonhosted.org/packages/e1/6c/ff793f5b8bc5e8548f83a26ef776df7490610cd7a6d0678319b3d6aa4e7b/hyperframe-6.2.1.tar.gz"
    sha256 "658cb6ca4f0e58c48650f696e47f77cb4245c717f0ecb26b07eb6adabdc6f12f"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/f4/93/83426e4c44739bb1a111a50d9bbb4a6153da9626b0a662a5abf646d95a02/idna-3.22.tar.gz"
    sha256 "136575f565152762663bf6bd8c7f11b78fc2e31c9b7bc2305c5a7bc61b7788ed"
  end

  resource "importlib-metadata" do
    url "https://files.pythonhosted.org/packages/e7/72/c600ae4f68c28fc19f9c31b9403053e5dbb8cace2e6842c7b7c3e4d42fe9/importlib_metadata-8.9.0.tar.gz"
    sha256 "58850626cef4bd2df100378b0f2aea9724a7b92f10770d547725b047078f99ee"
  end

  resource "jaraco-classes" do
    url "https://files.pythonhosted.org/packages/06/c0/ed4a27bc5571b99e3cff68f8a9fa5b56ff7df1c2251cc715a652ddd26402/jaraco.classes-3.4.0.tar.gz"
    sha256 "47a024b51d0239c0dd8c8540c6c7f484be3b8fcf0b2d85c13825780d3b3f3acd"
  end

  resource "jaraco-context" do
    url "https://files.pythonhosted.org/packages/af/50/4763cd07e722bb6285316d390a164bc7e479db9d90daa769f22578f698b4/jaraco_context-6.1.2.tar.gz"
    sha256 "f1a6c9d391e661cc5b8d39861ff077a7dc24dc23833ccee564b234b81c82dfe3"
  end

  resource "jaraco-functools" do
    url "https://files.pythonhosted.org/packages/6c/1f/c23395957d41ccf27c4e535c3d334c4051e5395b3752057ba4cbaec35c56/jaraco_functools-4.6.0.tar.gz"
    sha256 "880c577ec9720b3a052d5bc611fb9f2269b3d87902ef42440df443b88e443280"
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

  resource "jsonpatch" do
    url "https://files.pythonhosted.org/packages/39/ae/1d5af7d1a2ba1a9be989cada1bcf7789f5ddb7689899861c57518964e474/jsonpatch-1.49.tar.gz"
    sha256 "6cda5c2a85f8be92056a05122e57aedfe5e7580ff9e0c62624071cd5f45465cb"
  end

  resource "jsonpointer" do
    url "https://files.pythonhosted.org/packages/db/9c/b1914e246ab90ff7eee219784af6251debfa22afd154178f914943aa698a/jsonpointer-3.13.tar.gz"
    sha256 "55582f38c602adab3fb6866643d5aa60c5744c716f1aec98f943f3d5bccebf20"
  end

  resource "jsonschema" do
    url "https://files.pythonhosted.org/packages/b3/fc/e067678238fa451312d4c62bf6e6cf5ec56375422aee02f9cb5f909b3047/jsonschema-4.26.0.tar.gz"
    sha256 "0c26707e2efad8aa1bfc5b7ce170f3fccc2e4918ff85989ba9ffa9facb2be326"
  end

  resource "jsonschema-specifications" do
    url "https://files.pythonhosted.org/packages/19/74/a633ee74eb36c44aa6d1095e7cc5569bebf04342ee146178e2d36600708b/jsonschema_specifications-2025.9.1.tar.gz"
    sha256 "b540987f239e745613c7a9176f3edb72b832a4ac465cf02712288397832b5e8d"
  end

  resource "keyring" do
    url "https://files.pythonhosted.org/packages/43/4b/674af6ef2f97d56f0ab5153bf0bfa28ccb6c3ed4d1babf4305449668807b/keyring-25.7.0.tar.gz"
    sha256 "fe01bd85eb3f8fb3dd0405defdeac9a5b4f6f0439edbb3149577f244a2e8245b"
  end

  resource "langchain" do
    url "https://files.pythonhosted.org/packages/97/c7/45904e7289783b3c4b25e8115b1ef6df8d52c6fd46f65c1a81ced609cec8/langchain-1.7.1.tar.gz"
    sha256 "764a3f4827b328217d213df3f3e984bc3af2ea74644a3a9bcffecf6329931cd1"
  end

  resource "langchain-anthropic" do
    url "https://files.pythonhosted.org/packages/e0/78/0d8621481afba0ff7157f5cb8daf6cf3f20f4cee7a1911e3f6d663753111/langchain_anthropic-1.9.3.tar.gz"
    sha256 "b3d50cf02ab6cbe7a3c158a0aa8cf7d4058322f225f493f23f7e64da533bd3b9"
  end

  resource "langchain-core" do
    url "https://files.pythonhosted.org/packages/bb/10/89255e189bf69f923d73f2c3a31755282c2f564359f08c11555a2b7080cf/langchain_core-1.9.6.tar.gz"
    sha256 "da9ae579615a3b4fc03f98d8df7be08d5889efad06a08eb9fc96ab2020fb62ec"
  end

  resource "langchain-deepseek" do
    url "https://files.pythonhosted.org/packages/14/ea/61a0ab4a9dd842cb101aa1dd34789b486465b1c29e7b36260e086be0bac0/langchain_deepseek-1.2.1.tar.gz"
    sha256 "9af0e5e5834368fa6f822b07afe2bb2c7acaa8cfdbe96db0a64794aed6358958"
  end

  resource "langchain-google-genai" do
    url "https://files.pythonhosted.org/packages/d8/89/94e1a86b0d677c9ad7e061126be06b75c1ce70584eac2a60768861bd036e/langchain_google_genai-4.6.1.tar.gz"
    sha256 "45464292673e5a7052188c7938a278222018554de2b084df27b3a92d81909e35"
  end

  resource "langchain-groq" do
    url "https://files.pythonhosted.org/packages/8f/6b/f20ff541e7d50848306c379541bc204b77ffff07b088688b3d78fe1072fb/langchain_groq-1.2.1.tar.gz"
    sha256 "0ce10a14be647bf7d1c1c66348c8d7124a8ab6857cc6d65e4984fed7b2215752"
  end

  resource "langchain-litellm" do
    url "https://files.pythonhosted.org/packages/5c/97/eaf503ff51aef60fc6aea6099283b9dd453ee3f37d89fac4a08f75017c40/langchain_litellm-0.12.0.tar.gz"
    sha256 "fbd2066d4881addcbbd1f6bb1326f2b7f2ed59a988442810bdddd7c048d51fa9"
  end

  resource "langchain-ollama" do
    url "https://files.pythonhosted.org/packages/26/90/d9ce5218e10b01088f4d2cc945c2331efd1834dbc22b23ff1bfeacc7619f/langchain_ollama-1.2.0.tar.gz"
    sha256 "779e1d9c8c74a9bd870f3a464028e14fc29a8b3e54e0cdd14965c6e200009362"
  end

  resource "langchain-openai" do
    url "https://files.pythonhosted.org/packages/e9/a4/581fb33674b0e428911823cdb17681d0d439b918dc45a4556ef0752aa187/langchain_openai-1.8.11.tar.gz"
    sha256 "5d7c6f546685d3c6226d0fee2ed1ee979b9c3562ede93f24d691aa69392e2a9d"
  end

  resource "langchain-protocol" do
    url "https://files.pythonhosted.org/packages/a2/5c/94ffa0c0b9445ac284bf7c0aebf2fa3a32bdf27c20aaf2f061746375b670/langchain_protocol-0.0.22.tar.gz"
    sha256 "61267bc9f478c9df35ccdafd9fdf556b2698435232d59def54b3809bb02585bb"
  end

  resource "langchain-text-splitters" do
    url "https://files.pythonhosted.org/packages/90/52/bf954839dd1ed651caaca7bd3f8e855d9cf86adf9e9a3b3d5805c6e1298d/langchain_text_splitters-1.2.0.tar.gz"
    sha256 "b1910bc42bc4b708411f0df009b7f1b6fdcc96e52f0847f6a5a5c70deec4b91f"
  end

  resource "langchain-xai" do
    url "https://files.pythonhosted.org/packages/6e/ed/5c116b71d97839e1955355eb2e707547ee7ee5f17c6b3240741627d781e0/langchain_xai-1.4.1.tar.gz"
    sha256 "46f8fe723cf0664e01ea16d018ef5d6c201973efcbdc95e9fd15275f8edbc290"
  end

  resource "langgraph" do
    url "https://files.pythonhosted.org/packages/c7/fd/8848ede49bf4ac61ab26aed865819c5a70dac7179f563fdb3ab6b6eb1458/langgraph-1.3.6.tar.gz"
    sha256 "4e9efa2168ce3e9412f3f407c6c684d8a0356225a479a04f2359a41e377bb181"
  end

  resource "langgraph-checkpoint" do
    url "https://files.pythonhosted.org/packages/81/0f/822beb731e1f4cd5170aad0ef31aac9cfd9fa3fd1c3255e509bf7ba808da/langgraph_checkpoint-4.4.2.tar.gz"
    sha256 "7d2ed8f29b3432cec5051bb6980ba0c317849abd00e720f1b3ef81ba5e8fd680"
  end

  resource "langgraph-prebuilt" do
    url "https://files.pythonhosted.org/packages/33/27/92246f07cd718d2ab05f1b0bd618d47a20efd63b854690c04b4b175597c3/langgraph_prebuilt-1.2.0.tar.gz"
    sha256 "be81b0cc2784ab3d67be52e3c1d63bcaceaff96d8545f67891b80ed4e90cf601"
  end

  resource "langgraph-sdk" do
    url "https://files.pythonhosted.org/packages/de/c9/a42b8875312dc2a694aea5a774f79d0f06b4d5753b2392dc72e4070233d3/langgraph_sdk-0.4.17.tar.gz"
    sha256 "aab5b3e41c06c98f3d5e226506f7acb8605e88386c1c5289e57c51e5d425d4fa"
  end

  resource "langsmith" do
    url "https://files.pythonhosted.org/packages/5f/e7/069a9e4843f3dc6f0948760a58dfa721d5135a7886e6951daff6d8208460/langsmith-0.18.3.tar.gz"
    sha256 "6f5508d2a4851191174d67e0093de283352b7320354a8542ca62e44f428fba6c"
  end

  resource "linkify-it-py" do
    url "https://files.pythonhosted.org/packages/eb/8a/96f4a7347bf753e2b383d4b6234ad3a913549015472884c85ff3705b6663/linkify_it_py-2.2.3.tar.gz"
    sha256 "a0b0f5a80780d0898e414976c3f1aebba64247f2cdcefaa3f9565a8e1af7a767"
  end

  resource "litellm" do
    url "https://files.pythonhosted.org/packages/40/be/afedc2b2f17a7dbe68de88d80976b2b3a9e68249c0590215470a0840964b/litellm-1.115.0.tar.gz"
    sha256 "d72cde465cfb2491e6707237ff49eb11e065965ca7e5ee25ba1883c914974594"
  end

  resource "markdown-it-py" do
    url "https://files.pythonhosted.org/packages/d6/42/7307c420a8571c10f5a10ecc9f5cccbb433093f4ba69e03f32efb09e05e6/markdown_it_py-4.4.0.tar.gz"
    sha256 "fd3818d620986c906b06e15cd8d2013a55fe58c948ce1fe6f2ebf926145a0503"
  end

  resource "markupsafe" do
    url "https://files.pythonhosted.org/packages/38/9b/e422a865e1d5d57d0e509b4e0bf1c1a70a7f6382c29a5aa428df994c8bc8/markupsafe-3.0.4.tar.gz"
    sha256 "2e9ad7dd851bf45fab9f75cbff4cb493fee9979e8d8c7c9c3ee119022518edd6"
  end

  resource "mcp" do
    url "https://files.pythonhosted.org/packages/b4/15/6cf6ac2bd3132052f1339f366a5684940083a291834ce973bd6cead7c083/mcp-2.4.1.tar.gz"
    sha256 "9617ceb4193b1f6600c38749a71a5ec707fbc1201f8ae5bff2d951252eb5030d"
  end

  resource "mcp-types" do
    url "https://files.pythonhosted.org/packages/7b/c6/7826eabde68c0a74093477d0f07d81b418ceaa49812a5e19d8745c017af9/mcp_types-2.4.1.tar.gz"
    sha256 "330e190ecf6bf41386cf101fd275545f68479887c2c44d622658d749b367295a"
  end

  resource "mdit-py-plugins" do
    url "https://files.pythonhosted.org/packages/29/89/fdbd5e6b47375564709eacb00d1c546e5f707d2a4e834e40ba8e7f77460d/mdit_py_plugins-0.8.0.tar.gz"
    sha256 "7a6e8cfb7e01906ea60ac6d81b2375090a06e32484fcf2f6aa55dd56b00c3c26"
  end

  resource "mdurl" do
    url "https://files.pythonhosted.org/packages/d6/54/cfe61301667036ec958cb99bd3efefba235e65cdeb9c84d24a8293ba1d90/mdurl-0.1.2.tar.gz"
    sha256 "bb413d29f5eea38f31dd4754dd7377d4465116fb207585f97bf925588687c1ba"
  end

  resource "meteorjson" do
    url "https://files.pythonhosted.org/packages/6b/5f/a1672c32245cba237bbd77c2fafbb07ca50fd5330c1268c694259ddbc947/meteorjson-3.13.0.tar.gz"
    sha256 "0e88f4df859e88580cda521e9c84a22260f35cddd94fe9be91b2938e6ba35cdd"
  end

  resource "more-itertools" do
    url "https://files.pythonhosted.org/packages/ea/5d/38b681d3fce7a266dd9ab73c66959406d565b3e85f21d5e66e1181d93721/more_itertools-10.8.0.tar.gz"
    sha256 "f638ddf8a1a0d134181275fb5d58b086ead7c6a72429ad725c67503f13ba30bd"
  end

  resource "multidict" do
    url "https://files.pythonhosted.org/packages/92/4d/3739e382b5af9b00f9a28e139931dcdb435e846627799766888ade5ffffa/multidict-7.3.0.tar.gz"
    sha256 "585b872616cf8b13fb406ade703174f8adc7787e947e2819ce7558cb6e56ae1c"
  end

  resource "nest-asyncio" do
    url "https://files.pythonhosted.org/packages/83/f8/51569ac65d696c8ecbee95938f89d4abf00f47d58d48f6fbabfe8f0baefe/nest_asyncio-1.6.0.tar.gz"
    sha256 "6f172d5449aca15afd6c646851f4e31e02c598d553a667e38cafa997cfec55fe"
  end

  resource "ollama" do
    url "https://files.pythonhosted.org/packages/2b/27/5be700d820dc5e429519777bb97102576042e1168ccd138c61774b7eb6d2/ollama-0.6.5.tar.gz"
    sha256 "0d1eb35e5ed7ab98c87a08b2f9012abb491ce96cedfcc06ee3985f384d5284cd"
  end

  resource "openai" do
    url "https://files.pythonhosted.org/packages/b5/6e/ef3676470109552dd10d01c767ac68cb1cdcf8cef4c0ec08509b9920d43c/openai-3.76.1.tar.gz"
    sha256 "04d08c01d7ed55cee7adb92476b4832f17f153e361acd8c7beb7f719cde89201"
  end

  resource "opentelemetry-api" do
    url "https://files.pythonhosted.org/packages/ce/34/4c10355ecd42186c1b6585ec1bb8515e7ea2b62aa271664feb60f723e9e1/opentelemetry_api-1.46.2.tar.gz"
    sha256 "8d740299afccbd592fce4e3b37cb48f5f4719ed1ace5415b6e5db9654725ad16"
  end

  resource "orjson" do
    url "https://files.pythonhosted.org/packages/f2/72/380b97dc45bd162d23afe5194721ef678d9eac7cfaa549fe2873f7f0a518/orjson-3.13.0.tar.gz"
    sha256 "d1de5eb04485110c5da4c657e49168995d55e076b1ce60f1a042e254f4186c4f"
  end

  resource "ormsgpack" do
    url "https://files.pythonhosted.org/packages/aa/cf/6fc4c892122f46d0660fa99e9a07514511bb6b33865e1629af88d7534ed9/ormsgpack-1.13.1.tar.gz"
    sha256 "803143ae0ab68e55baa14967595332e5c372b7f27f1ddf1b5b115329b17ccc41"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "par-ai-core" do
    url "https://files.pythonhosted.org/packages/dc/ff/4873a92ea7c0b2e140d76c73b7d6f4c5f3a3acc5b8ea0f845b6344e3bd49/par_ai_core-0.5.14.tar.gz"
    sha256 "69ef65aabdc9a8eb83ec9ea52211c1f3ce120da252eb4ee45c7cbd5073e9ed47"
  end

  resource "pathspec" do
    url "https://files.pythonhosted.org/packages/5a/82/42f767fc1c1143d6fd36efb827202a2d997a375e160a71eb2888a925aac1/pathspec-1.1.1.tar.gz"
    sha256 "17db5ecd524104a120e173814c90367a96a98d07c45b2e10c2f3919fff91bf5a"
  end

  resource "pkgconfig" do
    url "https://files.pythonhosted.org/packages/52/fd/0adde075cd3bfecd557bc7d757e00e231d34d8a6edb4c8d1642759254c21/pkgconfig-1.6.0.tar.gz"
    sha256 "4a5a6631ce937fafac457104a40d558785a658bbdca5c49b6295bc3fd651907f"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/b8/8d/c3b0840a40572d99481fdec63432d5c628be59b9757f1c94252c6196a8b6/platformdirs-4.16.0.tar.gz"
    sha256 "95b650a05a7ff99a7b1dc618e19ae3fd4711431d0bd42fef3ece7d4014b6a2ef"
  end

  resource "pluggy" do
    url "https://files.pythonhosted.org/packages/bf/db/7fc19e6f2dc92a966727031389fc2e08b558f0f25eb7403c1119ad4713cd/pluggy-1.7.0.tar.gz"
    sha256 "d1eaa46ebb595891b860ab086b4d09c8588af65ebd4361b8e8f4bb8920b90ba8"
  end

  resource "poetry-core" do
    url "https://files.pythonhosted.org/packages/42/b5/50f1fda26c4fe5b1d6ce5cdf0391bdfa1ca12fdcb8ad68344d5cf678fc90/poetry_core-2.5.0.tar.gz"
    sha256 "81d04c9253b19d0604718268d781867c8f7b2128e5b25bbf1e84141eec6b89c4"
  end

  resource "propcache" do
    url "https://files.pythonhosted.org/packages/b3/9a/9fbf4e4ec0c2d7f1c32519fff782ef467859b8faa9fbc5331a96f6395d43/propcache-0.5.4.tar.gz"
    sha256 "ff6b113f50bc066a698db5d944d2c6dc7507168dd3341e255a8892fd0715a558"
  end

  resource "pyasn1" do
    url "https://files.pythonhosted.org/packages/88/7e/3c0da41061a2021cac7cd524fd57092adbe5b515e8bf9005702e366802e2/pyasn1-0.6.5.tar.gz"
    sha256 "6b11616a6bcf3a40e635f082bb232fa57b5e0dd7f517bd7ddd69ec3794508a47"
  end

  resource "pyasn1-modules" do
    url "https://files.pythonhosted.org/packages/e9/e6/78ebbb10a8c8e4b61a59249394a4a594c1a7af95593dc933a349c8d00964/pyasn1_modules-0.4.2.tar.gz"
    sha256 "677091de870a80aae844b1ca6134f54652fa2c8c5a52aa396440ac3106e941e6"
  end

  resource "pydantic-settings" do
    url "https://files.pythonhosted.org/packages/5b/4f/bc9ffaa137ad0f0b0391632531e089cb0a6cfc879d7ef3185cfc00af60ab/pydantic_settings-2.16.4.tar.gz"
    sha256 "673acf91cd87e608bdebb9fe45796ba643714357299f9484642d5601b145b508"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/79/ed/5d12f19e8ad5e6a2ba0e1e10cdb1de6ee77a266065dc893645412aeb82bc/pygments-2.21.1.tar.gz"
    sha256 "53c6f74de0141a082ac434e208b3f467b4698804b75b40e5e1570f331b04243d"
  end

  resource "pyjwt" do
    url "https://files.pythonhosted.org/packages/43/ea/5194e52748b0da83d71e082d75496eaec6e58f419f5e184786ded517e6a9/pyjwt-2.15.1.tar.gz"
    sha256 "4f259e80cdfb6b3fc18a7de51fd1ef9ec79652f25019bae68975ca2468a34df8"
  end

  resource "pypdf" do
    url "https://files.pythonhosted.org/packages/34/eb/29d0fc2724ebf0d78be78e6d3f48b2eb3bb44440136b666a0becc2ce99b9/pypdf-7.4.2.tar.gz"
    sha256 "f1051628b0743fbbb547b7d2a2cfac8a66dafd038605502b8a0f5fd815ce9f59"
  end

  resource "python-dateutil" do
    url "https://files.pythonhosted.org/packages/18/39/b3927f3616f6223832f9b760e4208e8a7c7e1dea2b4d9ad7d32a5d214c3a/python_dateutil-4.0.0.tar.gz"
    sha256 "d7295ff14fdc0f92f662100bfb6c551d160ca090f2939f1ec5b9794265c03f06"
  end

  resource "python-dotenv" do
    url "https://files.pythonhosted.org/packages/74/26/2fbeedb218a787a5eea551c7532cac4e009f83d689dd2faa0d0353473f86/python_dotenv-1.2.4.tar.gz"
    sha256 "f0d53e69935a851c0dcc78f3ab7aaccd8cabef0b92382b576b824212902873c0"
  end

  resource "python-multipart" do
    url "https://files.pythonhosted.org/packages/fa/17/7e96d50b03f937bdd5702269da3c680d4fcd483f29d7caa6a38696332743/python_multipart-0.0.37.tar.gz"
    sha256 "fb853e2f2e160cd6139a296c638bb656ab78c5fd37ae07b73e50801b7d936808"
  end

  resource "python-sbom-backend" do
    url "https://files.pythonhosted.org/packages/d7/6a/9751679fadb651ca4566fef14e5c7edad316ef885e6f5f5a089c4ffc5ba6/python_sbom_backend-0.1.2.tar.gz"
    sha256 "2c84213b403651550fe36053b90ef825346d20d69f93f56e835950b824bf13e4"
  end

  resource "pytz" do
    url "https://files.pythonhosted.org/packages/f5/b0/168030b0bfcc334cf09fa3313afdb888d892c8a0027324683d1de0ec277e/pytz-2026.6.tar.gz"
    sha256 "3b0fc2727707663d6e517936f444fd8a8b240f1fc32f4bf7ee03274245945284"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
    sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
  end

  resource "referencing" do
    url "https://files.pythonhosted.org/packages/22/f5/df4e9027acead3ecc63e50fe1e36aca1523e1719559c499951bb4b53188f/referencing-0.37.0.tar.gz"
    sha256 "44aefc3142c5b842538163acb373e24cce6632bd54bdb01b21ad5863489f50d8"
  end

  resource "regex" do
    url "https://files.pythonhosted.org/packages/07/c4/4f9c38260e34c1c27d95a58e3a9df2e8a5718aa97a9d909e9bedcb134219/regex-2026.12.23.tar.gz"
    sha256 "eb23d2a9bb8380da2fd1020325c225f4d1131e748e965fce793b84b6b002fbbd"
  end

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"
  end

  resource "requests-toolbelt" do
    url "https://files.pythonhosted.org/packages/f3/61/d7545dafb7ac2230c70d38d31cbfe4cc64f7144dc41f6e4e4b78ecd9f5bb/requests-toolbelt-1.0.0.tar.gz"
    sha256 "7681a0a3d047012b5bdc0ee37d7f8f07ebe76ab08caeccfc3921ce23c88d5bc6"
  end

  resource "rich" do
    url "https://files.pythonhosted.org/packages/c0/8f/0722ca900cc807c13a6a0c696dacf35430f72e0ec571c4275d2371fca3e9/rich-15.0.0.tar.gz"
    sha256 "edd07a4824c6b40189fb7ac9bc4c52536e9780fbbfbddf6f1e2502c31b068c36"
  end

  resource "rich-pixels" do
    url "https://files.pythonhosted.org/packages/31/71/6d5cd4b8d67cd49366eda19aaf37f20094ce562223a91166109202590237/rich_pixels-3.0.1.tar.gz"
    sha256 "4a81977d45437ce5009cdcaf70af80256c3bdfab870e87ab802c577ba4133235"
  end

  resource "s3transfer" do
    url "https://files.pythonhosted.org/packages/47/f9/03a60ad391a66115dd45ffc4b34195d472db5722918aef9e097714fa05e4/s3transfer-0.19.5.tar.gz"
    sha256 "7678443a7355e24cf8ccd23626211aa95080518465c5a89e8b2e74e3989e40bb"
  end

  resource "semantic-version" do
    url "https://files.pythonhosted.org/packages/7d/31/f2289ce78b9b473d582568c234e104d2a342fd658cc288a7553d83bb8595/semantic_version-2.10.0.tar.gz"
    sha256 "bdabb6d336998cbb378d4b9db3a4b56a1e3235701dc05ea2690d9a997ed5041c"
  end

  resource "semver" do
    url "https://files.pythonhosted.org/packages/bd/06/bef2db55012e56fc92c0fa9dd29feb5f2af4936a0e171c54d30949ff47ce/semver-3.2.2.tar.gz"
    sha256 "ac792a1e542488942e6f13c86a5357c32aa2563a7c5f40b05fd5ff6ef6049dc1"
  end

  resource "setuptools-rust" do
    url "https://files.pythonhosted.org/packages/e0/16/250584d5e4838b75d6475a07a89bacb2f36272d97314f68fd1e895d38831/setuptools_rust-1.14.0.tar.gz"
    sha256 "506bcfa4431dfdc864b669e254c5573e309adce30802b2c41a736804d0450135"
  end

  resource "setuptools-scm" do
    url "https://files.pythonhosted.org/packages/85/d8/fc143f88819ccf10ba2388ba86732ee2de193e578234e25a783f6cc14bf7/setuptools_scm-10.3.4.tar.gz"
    sha256 "a69f28bfc245608781205e912faae437c2b2165773afa4e7b979d77447a69dd2"
  end

  resource "sniffio" do
    url "https://files.pythonhosted.org/packages/a2/87/a6771e1546d97e7e041b6ae58d80074f81b7d5121207425c964ddf5cfdbd/sniffio-1.3.1.tar.gz"
    sha256 "f4324edc670a0f49750a81b895f35c3adb843cca46f0530f79fc1babb23789dc"
  end

  resource "soupsieve" do
    url "https://files.pythonhosted.org/packages/57/81/cca525e61310a48ce0e1e52e91e6decd9dbdf3c2c349ff650a97fb401378/soupsieve-4.1.6.tar.gz"
    sha256 "7bf8e1f92ffd3fffa5ed6e6bea5522ffebb7ea54e1d50e53552f3f5973bd6290"
  end

  resource "sse-starlette" do
    url "https://files.pythonhosted.org/packages/e5/74/65d52700401033bd2a0f230f92d909c66e08057a8adbe910acf5ad77bce0/sse_starlette-4.0.1.tar.gz"
    sha256 "9c17694696fc98f91a5bf2b358c9e2d6c9269e44ad452f4f8feb5c124dcc9e38"
  end

  resource "starlette" do
    url "https://files.pythonhosted.org/packages/91/87/250059077b15ef8892c054aa12a5cf4c7dc9e546c5d91bc07ccfb04c6e56/starlette-1.11.2.tar.gz"
    sha256 "1b1fea89bb142be4c71d5f5570ad4f113a418c5909c5bb351a69a041a4cd89dc"
  end

  resource "tenacity" do
    url "https://files.pythonhosted.org/packages/47/c6/ee486fd809e357697ee8a44d3d69222b344920433d3b6666ccd9b374630c/tenacity-9.1.4.tar.gz"
    sha256 "adb31d4c263f2bd041081ab33b498309a57c77f9acf2db65aadf0898179cf93a"
  end

  resource "textual" do
    url "https://files.pythonhosted.org/packages/00/21/39a76b01bd5eea82a04baaca7580e105d8c59450df03998345bb2cfb307b/textual-8.2.8.tar.gz"
    sha256 "3f106a9fbc73e39dd266c9712432087de78a6d644084c7c241d6a25c3169115b"
  end

  resource "textual-fspicker" do
    url "https://files.pythonhosted.org/packages/dd/86/0c54609a006db9830d220285f77a353175ef6a105d6498e4b313f8b8ae59/textual_fspicker-1.1.0.tar.gz"
    sha256 "d881c0a825918631f33d22a2a571f67b4dc9fa02aed8df66c0c57374054f0d24"
  end

  resource "tiktoken" do
    url "https://files.pythonhosted.org/packages/66/62/167a842aa0429d45f5e797354fd4343a96f6043d67d0513c675c7b8d36e6/tiktoken-0.14.0.tar.gz"
    sha256 "231dec90efcdccf1b565a1416107736f1e09b1a08fe736ef9d6363e626d03874"
  end

  resource "tokenizers" do
    url "https://files.pythonhosted.org/packages/e0/7c/2cabb2174e772636683008f2c5621949b645da7d303c596589e84516a184/tokenizers-0.23.3.tar.gz"
    sha256 "cded33237c77caeef62944d32aa9a7ef42bdce2b3497e18d137e072a8c4be438"
  end

  resource "tomlkit" do
    url "https://files.pythonhosted.org/packages/c9/85/4a7c68111c057a6498f5bc721ef93b388b420bb31d7020759f18a5f0c2ec/tomlkit-0.15.3.tar.gz"
    sha256 "b3c3020ec1a4bd469d12e31fb4da938e7f6ba758cdbec3fd9047db63120eaf81"
  end

  resource "tqdm" do
    url "https://files.pythonhosted.org/packages/68/5d/76f17d96e65e5f163a14e16be5e52e6b86aab549c9fd36a016e731256081/tqdm-4.70.2.tar.gz"
    sha256 "ade66c02b42aad5b97ae4ac56d6a3811e1bba404be081ae325e95d510f39079c"
  end

  resource "trove-classifiers" do
    url "https://files.pythonhosted.org/packages/bf/93/af436dfaa845cab5d96f0adbc1e4f3730532d37fa249e4eb796fb1d7fc82/trove_classifiers-2026.9.21.13.tar.gz"
    sha256 "0a9ebc8d4e2f3e8a22848c5258033035bec17a3012ac3fea16dbaa764489eb71"
  end

  resource "truststore" do
    url "https://files.pythonhosted.org/packages/ee/9f/c5201d42a484c061e528825fc8e2d565f5abd50a4ced6fb7d29c4ec99b2b/truststore-0.10.5.tar.gz"
    sha256 "30d36967ccaded5cbb38d602c433f53600036c79d502f4533a49b60a03bbefcd"
  end

  resource "typing-extensions" do
    url "https://files.pythonhosted.org/packages/f6/cc/6253133b5bb138fc3306cebfbda2c520f545d36b5be2c7255cc528bb45d6/typing_extensions-4.16.0.tar.gz"
    sha256 "dc983d19a509c94dba722ee6abd33940f7c05a89e243c47e907eb4db6f1a43e5"
  end

  resource "typing-inspection" do
    url "https://files.pythonhosted.org/packages/ff/50/0195198eb1d75bab716bb0a813abea4cc394bfa17a92a189f021a34859af/typing_inspection-0.4.5.tar.gz"
    sha256 "7f16c411e7930dc79596d42ab44672a3fe5f60eb34b781a1647e7872363120c7"
  end

  resource "tzdata" do
    url "https://files.pythonhosted.org/packages/7a/29/6a1391d31cd00ff9e927215a224a880e1e84e826b64ba80a499e51c074d8/tzdata-2026.6.tar.gz"
    sha256 "85d2cd9c09f81f0bb29db27759fc83af4f1e620efb814f8c5bf8b4cc4feece6d"
  end

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/d4/a4/bbf89623456fed491a6620fb1983795ae40d3bdd29baa3816895f4047240/urllib3-2.8.1.tar.gz"
    sha256 "e7d3300530d62cdca7358781619e2d9ec169098e948ec0a2c5bef45b652f6b95"
  end

  resource "uuid-utils" do
    url "https://files.pythonhosted.org/packages/52/f5/3ed2797f0ecbb663d7ea1e4094c1b0de073c52fb7d68c99c8fd96d61cb5e/uuid_utils-1.3.0.tar.gz"
    sha256 "1c190a164ffaddfeb3ed5c2b01903b57330dd8857be7a63e05eda4e7c10c66b2"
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

  resource "websockets" do
    url "https://files.pythonhosted.org/packages/75/79/590c5f0cc7d1661195aeefccb0e342b79f4c77d368d526d028821a390332/websockets-17.4.tar.gz"
    sha256 "09d3939b70df0c8ad2da145ebd50978bccaee1d565e838b0e7921a34d38571eb"
  end

  resource "xdg-base-dirs" do
    url "https://files.pythonhosted.org/packages/0c/d7/e4723658e5a6e36de07c6b11428a83ad6d7cceaa5f28a77ac6dd46bc1565/xdg_base_dirs-6.1.0.tar.gz"
    sha256 "552729eabe55170f285954374f29bb03ba6b6dea10910f48785e69cb95215a06"
  end

  resource "xxhash" do
    url "https://files.pythonhosted.org/packages/c9/b5/3d11d3830ace56d67ea83136c24385c3b07da5a9bc62b73b0b94ac096da3/xxhash-4.1.0.tar.gz"
    sha256 "c9b288e4c1f5dae54417bc8a05e6f6daf505783d916b4783f4dd2f2e7d5db486"
  end

  resource "yarl" do
    url "https://files.pythonhosted.org/packages/75/16/e8be8e2fb175bbf41a0680381a319f1199fae256588241a2ac8677eafb49/yarl-1.25.1.tar.gz"
    sha256 "03dd38de09bc213e9a8b29761eec33ee1d5318dac0e49d8af36e4d27830e23a7"
  end

  resource "zipp" do
    url "https://files.pythonhosted.org/packages/18/05/ba1458dee0ac485b2a01071c1b88f5199fe878a485df482e10e1ef2205cc/zipp-4.1.2.tar.gz"
    sha256 "cf474b90b07ea932637e17c6b9479de2b2882900b0d311bdaf4f5c000a15a97f"
  end

  resource "zstandard" do
    url "https://files.pythonhosted.org/packages/a9/ba/74dc874b4da1f85dd007ab39aa8e3d740638c7f23b771241b91dc55fbff9/zstandard-0.26.0.tar.gz"
    sha256 "f8512a3ab00919f3a0352a02478b342bf33f6e71909a07e68a30a87b16c96471"
  end

  deny_network_access!

  def fetch
    # maturin runs `cargo metadata`, which needs crates for every target, not only the host.
    %w[jiter ormsgpack uuid-utils].each do |name|
      resource(name).stage { system "cargo", "fetch", "--locked" }
    end
    resource("litellm").stage { cd("litellm/rust") { system "cargo", "fetch", "--locked" } }
    resource("tokenizers").stage { cd("bindings/python") { system "cargo", "fetch", "--locked" } }
    # The tiktoken source archive has no Cargo.lock.
    resource("tiktoken").stage { system "cargo", "fetch" }
  end

  def install
    build_resources = %w[
      calver flit-core coherent-licensed markupsafe jinja2 packaging pathspec poetry-core dunamai pkgconfig
      python-sbom-backend semantic-version tomlkit trove-classifiers vcs-versioning setuptools-scm pluggy
      hatchling expandvars hatch-fancy-pypi-readme hatch-vcs setuptools-rust uv-dynamic-versioning
    ]

    # Some dependencies only attach an SBOM when python-sbom is available; skip that optional step.
    ENV["PYTHON_SBOM_DISABLE"] = "1"
    ENV["CARGO_NET_OFFLINE"] = "true"
    # The Rust extensions default to fat LTO with one codegen unit, which makes litellm's large workspace very slow.
    ENV["CARGO_PROFILE_RELEASE_LTO"] = "false"
    ENV["CARGO_PROFILE_RELEASE_CODEGEN_UNITS"] = "16"
    ENV.append_to_rustflags "-C link-arg=-Wl,-undefined,dynamic_lookup" if OS.mac?
    ENV.append_path "PYTHONPATH", formula_opt_libexec("cython")/Language::Python.site_packages("python3.15")
    ENV.append_path "PYTHONPATH", formula_opt_prefix("maturin")/Language::Python.site_packages("python3.15")

    venv = virtualenv_create(libexec, "python3.15")
    build_resources.each do |name|
      venv.pip_install resource(name), build_isolation: false
    end

    # Build pure-Python uv_build projects with hatchling instead of compiling uv.
    uv_resources = %w[textual-fspicker xdg-base-dirs]
    uv_resources.each do |name|
      resource(name).stage do
        inreplace "pyproject.toml" do |s|
          s.gsub!(/uv_build[<>=][^"]*/, "hatchling")
          s.gsub! "uv_build", "hatchling.build"
        end
        venv.pip_install Pathname.pwd, build_isolation: false
      end
    end

    # The jitterentropy source in aws-lc-sys must be compiled without optimization.
    ENV.O0 { venv.pip_install resource("litellm"), build_isolation: false }

    installed = [*build_resources, *uv_resources, "litellm"]
    venv.pip_install resources.reject { |r| installed.include?(r.name) }, build_isolation: false
    venv.pip_install_and_link buildpath, build_isolation: false
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/parllama --version")
    output = shell_output("#{bin}/parllama --starting-tab homebrew 2>&1", 2)
    assert_match "invalid choice: 'homebrew'", output

    ENV["LITELLM_LOCAL_MODEL_COST_MAP"] = "True"
    (testpath/"providers.py").write <<~PYTHON
      import litellm
      import tiktoken
      import tokenizers
      from langchain_google_genai import ChatGoogleGenerativeAI
      from par_ai_core.llm_providers import LlmProvider
      from parllama.secrets_manager import decrypt_with_password, encrypt_with_password, gen_salt

      salt = gen_salt()
      secret = encrypt_with_password("api key", "password", salt)
      assert secret != "api key"
      print(decrypt_with_password(secret, "password", salt), LlmProvider("Ollama").value)
    PYTHON
    assert_match "api key Ollama", shell_output("#{libexec}/bin/python providers.py")
  end
end
