class Pixelle < Formula
  include Language::Python::Virtualenv

  desc "Open-Source Multimodal AIGC Solution based on ComfyUI + MCP + LLM"
  homepage "https://github.com/ATH-MaaS/Pixelle-MCP"
  url "https://files.pythonhosted.org/packages/cf/6a/77b094ee9f63901e6eeb9adfe3d9e659f8c83586ef3f84c80f5249138045/pixelle-0.1.16.tar.gz"
  sha256 "d40534b739bcb76cb7266530ba65824a6ca73964d7b59b5d97b0d42722fbb0ff"
  license "MIT"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7ede5ee49bddf5bdbd3a64e5468e793add1bec1ac7c086cb3d2afc23da24923b"
    sha256 cellar: :any, arm64_tahoe:   "c04694e90bd77f115ecd83aba142278a94b83a26bc878ff28e8717e106339364"
    sha256 cellar: :any, arm64_sequoia: "1bc39263b1573d8ce67936efe686bcd1eac550ac91963808455ee921db014af2"
    sha256 cellar: :any, arm64_linux:   "69cbfd8d13b4ab0dad972c693ef7e1c62bc9e499baac8d136220e11bc57ba5d4"
    sha256 cellar: :any, x86_64_linux:  "3397f382562b11556c6e1ff29a30805bce28626da192cd87d93958f38f88540e"
  end

  depends_on "cmake" => :build # for pybind11
  depends_on "maturin" => :build
  depends_on "ninja" => :build # for pybind11
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "certifi" => :no_linkage
  depends_on "jpeg-turbo"
  depends_on "libyaml"
  depends_on "openssl@4"
  # Chainlit requires Python <3.14. The cryptography, pillow, pydantic and rpds-py formulae
  # do not support Python 3.13 any more, so these packages are resources.
  depends_on "python@3.13"
  depends_on "webp"

  uses_from_macos "libffi"
  uses_from_macos "xz" # for uv-build

  on_linux do
    depends_on "bzip2" # for uv-build
    depends_on "zlib-ng-compat"
  end

  # fastapi 0.137 and newer wrap included routers, but pixelle copies the plain route list of Chainlit's application.
  # litellm 1.92 and newer build a Rust workspace; pixelle only uses the plain `acompletion` call.
  # more-itertools 11.2 and newer need Flit 4, but other resources such as jinja2 and click need Flit 3.
  pypi_packages exclude_packages: "certifi",
                extra_packages:   %w[
                  calver coherent-licensed cython dunamai expandvars fastapi==0.136.3 flit-core flit-scm
                  hatch-fancy-pypi-readme hatch-vcs hatchling litellm==1.90.7 more-itertools==11.1.0 pathspec
                  pdm-backend pdm-pep517 pkgconfig pluggy poetry-core poetry-dynamic-versioning pybind11
                  python-sbom-backend scikit-build-core semantic-version setuptools setuptools-rust
                  setuptools-scm tomlkit trove-classifiers uv-build uv-dynamic-versioning vcs-versioning
                ]

  resource "aiofile" do
    url "https://files.pythonhosted.org/packages/3c/44/197525c542b37df85ee833888a78870e1d6edc35ad71b4de6c133e322880/aiofile-3.14.0.tar.gz"
    sha256 "f1ffb649886ebeae06dc7f756d47006310fd1dfa212f42a740e58f01f0ab04e8"
  end

  resource "aiofiles" do
    url "https://files.pythonhosted.org/packages/41/c3/534eac40372d8ee36ef40df62ec129bee4fdb5ad9706e58a29be53b2c970/aiofiles-25.1.0.tar.gz"
    sha256 "a8d728f0a29de45dc521f18f07297428d56992a742f0cd2701ba86e44d23d5b2"
  end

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

  resource "annotated-doc" do
    url "https://files.pythonhosted.org/packages/0b/7d/bdbf3062e5dae31da8b3de1e3269110beb93d268df4a7f6d22b167c6cee0/annotated_doc-0.0.7.tar.gz"
    sha256 "0a30ef8f5322a4173720ae6712dc9a5e58f5a19868f3f167b4b5778db066c2b5"
  end

  resource "annotated-types" do
    url "https://files.pythonhosted.org/packages/5f/56/a8120250d128bed162cd73c76d45f6ef9991f3e068f62a8ee060afa3104a/annotated_types-0.8.0.tar.gz"
    sha256 "13b2beaad985e05e2d6407ee4c4f35590b11f8d693a258a561055cac8f64cab7"
  end

  resource "anyio" do
    url "https://files.pythonhosted.org/packages/a1/98/7e457a3b014976887a050561955c0b76e1e7e2d6e27b78ecef2ef80518f2/anyio-4.16.0.tar.gz"
    sha256 "59bb03251907983d1603d27c3087ddb1e93299ea2163adcdba37899a4fb12ffb"
  end

  resource "asyncer" do
    url "https://files.pythonhosted.org/packages/33/29/b6e9cc2b554e62535e647065331258a44e3d44e384a09fa0d1178e023d2e/asyncer-0.0.20.tar.gz"
    sha256 "9e384a3e4ce13cff0caaca9dc0f242c3515ffd38589e8c657f1b80d98bff6fe5"
  end

  resource "attrs" do
    url "https://files.pythonhosted.org/packages/9a/8e/82a0fe20a541c03148528be8cac2408564a6c9a0cc7e9171802bc1d26985/attrs-26.1.0.tar.gz"
    sha256 "d03ceb89cb322a8fd706d4fb91940737b6642aa36998fe130a9bc96c985eff32"
  end

  resource "authlib" do
    url "https://files.pythonhosted.org/packages/98/bd/b9a04743846979e3c35dfe06cabebc9ad5ab918d2bc1d97dd850467b0ba6/authlib-1.10.0.tar.gz"
    sha256 "8c233b38d02c2fbae1da0c88b57f7b2333b433e25f930e06468d96f9c6570db7"
  end

  resource "beartype" do
    url "https://files.pythonhosted.org/packages/79/34/c0cfdaee9c796c8381439fed0fcab62810753b8b0adb1ec88fa7f41eaa5d/beartype-0.23.1.tar.gz"
    sha256 "8b805f246b32931c74f2b321ea0939fe5bb2ff43c12a3eff19cc4c854b832e1d"
  end

  resource "bidict" do
    url "https://files.pythonhosted.org/packages/a8/f2/8d2dd8276ca05e1f5157b6a0d34efb2f585f47a0fbed61e8aad04b221f0b/bidict-0.24.1.tar.gz"
    sha256 "4dca6c17f0b01700e9f24359daa5ebabf7be022d99f4cb2a257b6af2a5076c88"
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
    url "https://files.pythonhosted.org/packages/70/8f/a366660659cbbb76e9667021694495a74d4078074320cd6d757aeaa79fa2/cachetools-8.0.5.tar.gz"
    sha256 "cc2dbc2ee6c37e275b479eb2d3600582ac084a2018c19d2365be32f039264300"
  end

  resource "caio" do
    url "https://files.pythonhosted.org/packages/14/7e/21d62ed8a9fc28de1eeb6fac2049363ba00094c203f61469d5b58463b41c/caio-1.0.0.tar.gz"
    sha256 "73c0f37b67fd058ecbe46b981177eda48f76c28b98501aae6fb3390b2bc3f815"
  end

  resource "calver" do
    url "https://files.pythonhosted.org/packages/4a/96/0c57e3e228ffc54074867406b659b197678674f1f0bf600d114965289834/calver-2025.10.20.tar.gz"
    sha256 "c98b376c2424642224d456b2f70c51402343e008c63d204634665e1a2a2835f5"
  end

  resource "cffi" do
    url "https://files.pythonhosted.org/packages/9e/ef/008a1939e372c06329a3fce4279c02f328488f3526744906eeec3da7ad5f/cffi-2.1.1.tar.gz"
    sha256 "dd31f52ea1086513bb9df30f8fcee9b8918323ae067a3d5b78bc826a000712be"
  end

  resource "chainlit" do
    url "https://files.pythonhosted.org/packages/ca/44/7af8f57c9c1b4c2213cfd9b569e7673b44936abf67a0312e1c999e902003/chainlit-2.12.0.tar.gz"
    sha256 "53ca71c66fd98d417039ca5fa9c68349eb8eda771b7e0235a7da531f610fe5d0"
  end

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"
  end

  resource "chevron" do
    url "https://files.pythonhosted.org/packages/15/1f/ca74b65b19798895d63a6e92874162f44233467c9e7c1ed8afd19016ebe9/chevron-0.14.0.tar.gz"
    sha256 "87613aafdf6d77b6a90ff073165a61ae5086e21ad49057aa0e53681601800ebf"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "coherent-licensed" do
    url "https://files.pythonhosted.org/packages/cd/e9/63d2dcccb5496cc99d96f29a8a5f3e2c6ed0bba7fedb840862f92816ee17/coherent_licensed-0.5.2.tar.gz"
    sha256 "d8071403ce742d3ac3592ddc4fb7057a46caffb415b928b4d52802e5f208416d"
  end

  resource "colorama" do
    url "https://files.pythonhosted.org/packages/d8/53/6f443c9a4a8358a93a6792e2acffb9d9d5cb0a5cfd8802644b7b1c9a02e4/colorama-0.4.6.tar.gz"
    sha256 "08695f5cb7ed6e0531a20572697297273c47b8cae5a63ffc6d6ed5c201be6e44"
  end

  resource "cryptography" do
    url "https://files.pythonhosted.org/packages/e5/a7/3c9b78fd33e9c264b88fb9233dba784eb3516c892386b404f93e4cb5c68b/cryptography-51.0.1.tar.gz"
    sha256 "1f763c5bcb70bd3edcf94ba085ea576de3e1f8ca77703b7c06838a67762d7483"
  end

  resource "cuid2" do
    url "https://files.pythonhosted.org/packages/6e/e2/2d53c604e296ac60d68ea6b3a8eafc744cfecf0731d23a63246f035e08c4/cuid2-2.3.0.tar.gz"
    sha256 "7409caadbd83682f94eb2a2a7421b29bc72ff3d7535ce914cd134d9703828c2c"
  end

  resource "cyclopts" do
    url "https://files.pythonhosted.org/packages/cb/e5/871daafe63bbb90fb8e89c17b37ed822082a7f80e17024ce44fe2060cc77/cyclopts-5.10.0.tar.gz"
    sha256 "616becab116d5796c3a75b87b325927e3901ad5a5fdb764a307056a13ec27b90"
  end

  resource "cython" do
    url "https://files.pythonhosted.org/packages/98/de/dff7f5fcfd06a947b16bbd66568e3e8f291cd9a17c35fd04b43b5a7ad3bf/cython-3.3.2.tar.gz"
    sha256 "e789d9fd939b74fb8c572fc2b689e3b14bd141ba95243693a546064c8179a1d3"
  end

  resource "dataclasses-json" do
    url "https://files.pythonhosted.org/packages/64/a4/f71d9cf3a5ac257c993b5ca3f93df5f7fb395c725e7f1e6479d2514173c3/dataclasses_json-0.6.7.tar.gz"
    sha256 "b6b3e528266ea45b9535223bc53ca645f5208833c29229e847b3f26a1cc55fc0"
  end

  resource "deprecated" do
    url "https://files.pythonhosted.org/packages/49/85/12f0a49a7c4ffb70572b6c2ef13c90c88fd190debda93b23f026b25f9634/deprecated-1.3.1.tar.gz"
    sha256 "b1b50e0ff0c1fddaa5708a2c6b0a6588bb09b892825ab2b214ac9ea9d92a5223"
  end

  resource "distro" do
    url "https://files.pythonhosted.org/packages/fc/f8/98eea607f65de6527f8a2e8885fc8015d3e6f5775df186e443e0964a11c3/distro-1.9.0.tar.gz"
    sha256 "2fa77c6fd8940f116ee1d6b94a2f90b13b5ea8d019b98bc8bafdcabcdd9bdbed"
  end

  resource "dnspython" do
    url "https://files.pythonhosted.org/packages/76/49/900383b471c645a3c397f47b3211d1fcecb3a540c98f683494cdf86b33de/dnspython-2.9.2.tar.gz"
    sha256 "8d4d39a513e649d634004ce4d39ade2352efcea472a0247535a5c2d18a9d7ba9"
  end

  resource "docstring-parser" do
    url "https://files.pythonhosted.org/packages/e0/4d/f332313098c1de1b2d2ff91cf2674415cc7cddab2ca1b01ae29774bd5fdf/docstring_parser-0.18.0.tar.gz"
    sha256 "292510982205c12b1248696f44959db3cdd1740237a968ea1e2e7a900eeb2015"
  end

  resource "dunamai" do
    url "https://files.pythonhosted.org/packages/18/82/51a4e2ed9a7fef19888e5e0ba9a493c8f1878ab89b10b05cc9564b4f5df8/dunamai-1.26.5.tar.gz"
    sha256 "b1435d8d2b0aceef240cde8e8f6ba910e85b1aa0e22fa9e21454d2d22fb0a89c"
  end

  resource "email-validator" do
    url "https://files.pythonhosted.org/packages/c0/4d/f5e9d9de19f4b8f9e33d802fe3efb0ef96e88d4d6d45d604f335bef2f1ef/email_validator-2.4.0.tar.gz"
    sha256 "be487bc50bc3bd832a98515a55a15649d9bec06d954fa178663190714b6c4ee1"
  end

  resource "exceptiongroup" do
    url "https://files.pythonhosted.org/packages/85/ac/f882fe3234606340c8729372da0fb98c634b97a560c9d375d9afea21496b/exceptiongroup-1.3.2.tar.gz"
    sha256 "ca82e69f0cb535fbde934885744b67669a3efddd50fe7bc00d3398839fcaddec"
  end

  resource "expandvars" do
    url "https://files.pythonhosted.org/packages/9c/64/a9d8ea289d663a44b346203a24bf798507463db1e76679eaa72ee6de1c7a/expandvars-1.1.2.tar.gz"
    sha256 "6c5822b7b756a99a356b915dd1267f52ab8a4efaa135963bd7f4bd5d368f71d7"
  end

  resource "fastapi" do
    url "https://files.pythonhosted.org/packages/81/2d/ff8d91d7b564d464629a0fd50a4489c97fcb836ac230bf3a7269232a9b1f/fastapi-0.136.3.tar.gz"
    sha256 "e487fae93ad408e6f47641ee4dfe389864fd7bec92e547ea8498fc13f43e83ab"
  end

  resource "fastmcp" do
    url "https://files.pythonhosted.org/packages/0f/de/b318af3288e00622fe5a26c0d32c778e3ee596a2a82c7d6da7b98411aa40/fastmcp-3.4.17.tar.gz"
    sha256 "9281ce5ec0182d27f4f20bfe98f1d4819ead800a97b1594419dd8ba8942ba9d9"
  end

  resource "fastmcp-slim" do
    url "https://files.pythonhosted.org/packages/b4/b5/e05b746d9282e213d8633266a469af11b8eb693400250842275b5043c341/fastmcp_slim-3.4.17.tar.gz"
    sha256 "273c109759acce307df75ef31f6e3ccd221c602acee4b68ae52d5a312fa81977"
  end

  resource "fastuuid" do
    url "https://files.pythonhosted.org/packages/c3/7d/d9daedf0f2ebcacd20d599928f8913e9d2aea1d56d2d355a93bfa2b611d7/fastuuid-0.14.0.tar.gz"
    sha256 "178947fc2f995b38497a74172adee64fdeb8b7ec18f2a5934d037641ba265d26"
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

  resource "flit-scm" do
    url "https://files.pythonhosted.org/packages/e2/99/961b062461652435b6ad9042d2ffdd75e327b36936987c2073aa784334d5/flit_scm-1.7.0.tar.gz"
    sha256 "961bd6fb24f31bba75333c234145fff88e6de0a90fc0f7e5e7c79deca69f6bb2"
  end

  resource "frozenlist" do
    url "https://files.pythonhosted.org/packages/2d/f5/c831fac6cc817d26fd54c7eaccd04ef7e0288806943f7cc5bbf69f3ac1f0/frozenlist-1.8.0.tar.gz"
    sha256 "3ede829ed8d842f6cd48fc7081d7a41001a56f1f38603f9d49bf3020d59a31ad"
  end

  resource "fsspec" do
    url "https://files.pythonhosted.org/packages/77/cd/9be253869fc42e764de7f3dedd6969af7d44ff9c3375214a3442a6f3fc08/fsspec-2026.9.0.tar.gz"
    sha256 "0f08147951c8cb31d844c3547d631053b127863b60be04cf06e121333ee0e2fe"
  end

  resource "googleapis-common-protos" do
    url "https://files.pythonhosted.org/packages/62/b6/bc095b23a3e0d978e75c8c18cabe4c11f791837410670e4486f0d539bfba/googleapis_common_protos-1.76.0.tar.gz"
    sha256 "71db0e44a1d4c2dd024ebad44ca67129cc1e2892e4861df466764749d5ef8642"
  end

  resource "griffelib" do
    url "https://files.pythonhosted.org/packages/ca/bc/221710187cb9739b178bf3638bbe74928cde13bb95bd974d47eb162e6428/griffelib-2.5.0.tar.gz"
    sha256 "9b920dc4da5bcd5bd14b34a8bc5e757ac43f2b03e580836aaf393210fcec6375"
  end

  resource "grpcio" do
    url "https://files.pythonhosted.org/packages/2a/74/da73092a5af63c4b799df7c4062f6523b1a0a934fccdede1cbc2c0445a31/grpcio-1.86.1.tar.gz"
    sha256 "46458eb6eb1e12552f14fd6ef2d69cab1829828072553d41feb0ba4ec0128ce8"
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

  resource "hf-xet" do
    url "https://files.pythonhosted.org/packages/57/16/670f8c1f11c6ffe28390804cb8e0164fb1db17b263e4a898633b21ef8d8b/hf_xet-1.8.2.tar.gz"
    sha256 "bc5440eace7757dd6353bc93e55f8b22e3c3903f26373440fb70032758f0887f"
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

  resource "huggingface-hub" do
    url "https://files.pythonhosted.org/packages/6a/8f/690d128b12a6b6fca6d296e503808bbcf39112ca89f374d524dfa186992e/huggingface_hub-2.8.0.tar.gz"
    sha256 "4c14389247457225fa4f2eddbf59d39ec7fa5dcaec3d5d3aa641df19f443fa3e"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/f4/93/83426e4c44739bb1a111a50d9bbb4a6153da9626b0a662a5abf646d95a02/idna-3.22.tar.gz"
    sha256 "136575f565152762663bf6bd8c7f11b78fc2e31c9b7bc2305c5a7bc61b7788ed"
  end

  resource "importlib-metadata" do
    url "https://files.pythonhosted.org/packages/e7/72/c600ae4f68c28fc19f9c31b9403053e5dbb8cace2e6842c7b7c3e4d42fe9/importlib_metadata-8.9.0.tar.gz"
    sha256 "58850626cef4bd2df100378b0f2aea9724a7b92f10770d547725b047078f99ee"
  end

  resource "inflection" do
    url "https://files.pythonhosted.org/packages/e1/7e/691d061b7329bc8d54edbf0ec22fbfb2afe61facb681f9aaa9bff7a27d04/inflection-0.5.1.tar.gz"
    sha256 "1a29730d366e996aaacffb2f1f1cb9593dc38e2ddd30c91250c6dde09ea9b417"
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

  resource "jeepney" do
    url "https://files.pythonhosted.org/packages/7b/6f/357efd7602486741aa73ffc0617fb310a29b588ed0fd69c2399acbb85b0c/jeepney-0.9.0.tar.gz"
    sha256 "cf0e9e845622b81e4a28df94c40345400256ec608d0e55bb8a3feaa9163f5732"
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

  resource "joserfc" do
    url "https://files.pythonhosted.org/packages/74/31/5c3f27e82c92a7bbe1f028033ff19e0251540395c9be244c01a50de42bdb/joserfc-1.8.0.tar.gz"
    sha256 "cbf03cb2c6db8cc5289f1ef8718842e53dba244b4c0de5fefa0c0eaee4bde8db"
  end

  resource "jsonref" do
    url "https://files.pythonhosted.org/packages/aa/0d/c1f3277e90ccdb50d33ed5ba1ec5b3f0a242ed8c1b1a85d3afeb68464dca/jsonref-1.1.0.tar.gz"
    sha256 "32fe8e1d85af0fdefbebce950af85590b22b60f9e95443176adbde4e1ecea552"
  end

  resource "jsonschema" do
    url "https://files.pythonhosted.org/packages/b3/fc/e067678238fa451312d4c62bf6e6cf5ec56375422aee02f9cb5f909b3047/jsonschema-4.26.0.tar.gz"
    sha256 "0c26707e2efad8aa1bfc5b7ce170f3fccc2e4918ff85989ba9ffa9facb2be326"
  end

  resource "jsonschema-path" do
    url "https://files.pythonhosted.org/packages/39/79/cd02a4df6d9270efdc7d3feefe6edd730b0820c39eeaa107a2faee8322d5/jsonschema_path-0.5.0.tar.gz"
    sha256 "493b156ba895c97602655b620a8456caa2ce08c1aa389f5a7addec065e6e855c"
  end

  resource "jsonschema-specifications" do
    url "https://files.pythonhosted.org/packages/19/74/a633ee74eb36c44aa6d1095e7cc5569bebf04342ee146178e2d36600708b/jsonschema_specifications-2025.9.1.tar.gz"
    sha256 "b540987f239e745613c7a9176f3edb72b832a4ac465cf02712288397832b5e8d"
  end

  resource "keyring" do
    url "https://files.pythonhosted.org/packages/43/4b/674af6ef2f97d56f0ab5153bf0bfa28ccb6c3ed4d1babf4305449668807b/keyring-25.7.0.tar.gz"
    sha256 "fe01bd85eb3f8fb3dd0405defdeac9a5b4f6f0439edbb3149577f244a2e8245b"
  end

  resource "lazify" do
    url "https://files.pythonhosted.org/packages/24/2c/b55c4a27a56dd9a00bb2812c404b57f8b7aec0cdbff9fdc61acdd73359bc/Lazify-0.4.0.tar.gz"
    sha256 "7102bfe63e56de2ab62b3bc661a7190c4056771a8624f04a8b785275c3dd1f9b"
  end

  resource "litellm" do
    url "https://files.pythonhosted.org/packages/95/b5/79fbe6fcf7f6c4dc2f5ec1f2da6fe379bf603a232f16b2c8d28cfee401b2/litellm-1.90.7.tar.gz"
    sha256 "aede394b0879e62220d7273b271d9408c77b9c7f99915f2b364fcfaa6b573bb7"
  end

  resource "literalai" do
    url "https://files.pythonhosted.org/packages/7e/c1/7bd34ad0ae6cfd99512f8a40b28b9624c3b1f4e1d40c9038eabc2f870b15/literalai-0.1.201.tar.gz"
    sha256 "29e4ccadd9d68bfea319a7f0b4fc32611b081990d9195f98e5e97a14d24d3713"
  end

  resource "markdown-it-py" do
    url "https://files.pythonhosted.org/packages/d6/42/7307c420a8571c10f5a10ecc9f5cccbb433093f4ba69e03f32efb09e05e6/markdown_it_py-4.4.0.tar.gz"
    sha256 "fd3818d620986c906b06e15cd8d2013a55fe58c948ce1fe6f2ebf926145a0503"
  end

  resource "markupsafe" do
    url "https://files.pythonhosted.org/packages/38/9b/e422a865e1d5d57d0e509b4e0bf1c1a70a7f6382c29a5aa428df994c8bc8/markupsafe-3.0.4.tar.gz"
    sha256 "2e9ad7dd851bf45fab9f75cbff4cb493fee9979e8d8c7c9c3ee119022518edd6"
  end

  resource "marshmallow" do
    url "https://files.pythonhosted.org/packages/55/79/de6c16cc902f4fc372236926b0ce2ab7845268dcc30fb2fbb7f71b418631/marshmallow-3.26.2.tar.gz"
    sha256 "bbe2adb5a03e6e3571b573f42527c6fe926e17467833660bebd11593ab8dfd57"
  end

  resource "mcp" do
    url "https://files.pythonhosted.org/packages/ba/93/0142dc84a666daf8ad51a34268f34c12fd6fda4f3810c4be2504eecc8212/mcp-1.30.0.tar.gz"
    sha256 "445414625fce5c295faa505bb11bacece661ab6f4028d57c935db57820b7a3e4"
  end

  resource "mdurl" do
    url "https://files.pythonhosted.org/packages/d6/54/cfe61301667036ec958cb99bd3efefba235e65cdeb9c84d24a8293ba1d90/mdurl-0.1.2.tar.gz"
    sha256 "bb413d29f5eea38f31dd4754dd7377d4465116fb207585f97bf925588687c1ba"
  end

  resource "more-itertools" do
    url "https://files.pythonhosted.org/packages/de/1d/f4da6f02cdffe04d6362210b807146a26044c88d839208aec273bb0d9184/more_itertools-11.1.0.tar.gz"
    sha256 "48e8f4d9e7e5878571ecf6f2b4e57634f93cd474cc8cfbd2376f2d11b396e30d"
  end

  resource "multidict" do
    url "https://files.pythonhosted.org/packages/92/4d/3739e382b5af9b00f9a28e139931dcdb435e846627799766888ade5ffffa/multidict-7.3.0.tar.gz"
    sha256 "585b872616cf8b13fb406ade703174f8adc7787e947e2819ce7558cb6e56ae1c"
  end

  resource "mypy-extensions" do
    url "https://files.pythonhosted.org/packages/d0/6f/43edf3be2748d0e40974a5ee046a8bb4c9961a4bdd3e7d5c6dcbf32d1af6/mypy_extensions-1.2.0.tar.gz"
    sha256 "c6e275a07f1c2fc096b62940452d0eaa3f3af7de45d704787866240a7c6d5a51"
  end

  resource "nest-asyncio" do
    url "https://files.pythonhosted.org/packages/83/f8/51569ac65d696c8ecbee95938f89d4abf00f47d58d48f6fbabfe8f0baefe/nest_asyncio-1.6.0.tar.gz"
    sha256 "6f172d5449aca15afd6c646851f4e31e02c598d553a667e38cafa997cfec55fe"
  end

  resource "openai" do
    url "https://files.pythonhosted.org/packages/50/9a/8c75e8c8a5b407a0586faeb2afac91674ff955c191ecc1d6d3b6669f6788/openai-2.54.0.tar.gz"
    sha256 "e3e6f8bc1ba30ddf381ace1a14340eed381cb984a1a59bd0f34b5be3b5d49cfa"
  end

  resource "openapi-pydantic" do
    url "https://files.pythonhosted.org/packages/2b/32/0c9bd3e4e847cd6117b64dbef4cf810faa9cdbd6689323b811569cc8a1b8/openapi_pydantic-0.6.0.tar.gz"
    sha256 "11f3ac6ad41521fc156381ec587246b0c0ecea523bd9565ed74d3e7fac9d91cd"
  end

  resource "opentelemetry-api" do
    url "https://files.pythonhosted.org/packages/ce/34/4c10355ecd42186c1b6585ec1bb8515e7ea2b62aa271664feb60f723e9e1/opentelemetry_api-1.46.2.tar.gz"
    sha256 "8d740299afccbd592fce4e3b37cb48f5f4719ed1ace5415b6e5db9654725ad16"
  end

  resource "opentelemetry-exporter-http-transport" do
    url "https://files.pythonhosted.org/packages/c1/db/a5a34c9d3139ed5c5990215079b91bd1642e5deae952e67fb00cde82ff67/opentelemetry_exporter_http_transport-0.67b2.tar.gz"
    sha256 "4760070e15a3ae62ecbd82f3ac0534237330afb88972935c271ddae44a762564"
  end

  resource "opentelemetry-exporter-otlp-common" do
    url "https://files.pythonhosted.org/packages/1a/53/62f7f16e0b801a77891a7d8ab10b1b8514437b8b15ea19e4daba52b6e399/opentelemetry_exporter_otlp_common-0.67b2.tar.gz"
    sha256 "a3e5404a721af0f3a4232f49c26113eaf5ead0bc3528672c92502dd0a9e799e8"
  end

  resource "opentelemetry-exporter-otlp-proto-common" do
    url "https://files.pythonhosted.org/packages/c7/f5/029e9d2a91ac78150b93993550dbcd8c297458098480e7912ba131ed4083/opentelemetry_exporter_otlp_proto_common-1.46.2.tar.gz"
    sha256 "c0ecdecc4b61d05e5c9de29f86f89eac295a0320b26caf36f39b0c032ac87fdd"
  end

  resource "opentelemetry-exporter-otlp-proto-grpc" do
    url "https://files.pythonhosted.org/packages/a0/6e/90a3773d631fcb7caa63ef758038a3bdfc04c10e7833a047d2dd085babe5/opentelemetry_exporter_otlp_proto_grpc-1.46.2.tar.gz"
    sha256 "e5d5ab7575dd6e47b2091b8e9fe28200f20b534949ac23df1362ead9d3599775"
  end

  resource "opentelemetry-exporter-otlp-proto-http" do
    url "https://files.pythonhosted.org/packages/b4/c3/4368ba3a0da31085a49d818cab9576049b6d1977f99f6268018a44addb4a/opentelemetry_exporter_otlp_proto_http-1.46.2.tar.gz"
    sha256 "3fcceba18abd20c227250ec025c7f611f1db401a1f30707e6cabc903af8c9b6d"
  end

  resource "opentelemetry-instrumentation" do
    url "https://files.pythonhosted.org/packages/4d/fe/e2c28e4d8a0b6240390aecd3713215136159caf5e2a7235d826da24fdbcc/opentelemetry_instrumentation-0.67b2.tar.gz"
    sha256 "8fc455d16876dedab0289262dcc98af304641fcffcbd76065f8aafa396fe9cd8"
  end

  resource "opentelemetry-instrumentation-agno" do
    url "https://files.pythonhosted.org/packages/06/c4/1d64639d8245c3757408578b4e1c018cc06347900ea095c6559bbb6b70fa/opentelemetry_instrumentation_agno-0.64.2.tar.gz"
    sha256 "360703e151557bcdaf324c2ff9ea3550a195a8a89dc6576f33550de559763270"
  end

  resource "opentelemetry-instrumentation-alephalpha" do
    url "https://files.pythonhosted.org/packages/dc/28/7c6bb83974e8ab0fd3e589595ee16d7f2ab75e190c457bd068885716c591/opentelemetry_instrumentation_alephalpha-0.64.2.tar.gz"
    sha256 "727bb81372803bc0ac71069a6251e70c6b3f07cb805aa22cda6aa140b5b3cc8f"
  end

  resource "opentelemetry-instrumentation-anthropic" do
    url "https://files.pythonhosted.org/packages/a1/72/8dd47ee48f6ac7393d4620dba4c7a4233cd798209dd6a689dd7e441c5aae/opentelemetry_instrumentation_anthropic-0.64.2.tar.gz"
    sha256 "71f3c94abdb88f99507ed3bbbf2d5214e8167bde85df2e5ca312a1a9f4f79b26"
  end

  resource "opentelemetry-instrumentation-bedrock" do
    url "https://files.pythonhosted.org/packages/ef/08/72795dd8118bc458e847ac42cba6670d05d2f9d991c7b74c5acf26283232/opentelemetry_instrumentation_bedrock-0.64.2.tar.gz"
    sha256 "9a2b7605df90780222cc1ee96a02adf444506740dc1e105ba031d88ab1edd5fb"
  end

  resource "opentelemetry-instrumentation-chromadb" do
    url "https://files.pythonhosted.org/packages/4f/95/65cf8b83cc4845a7ead10e013922c953556babc06b1e0f333052194ae5b0/opentelemetry_instrumentation_chromadb-0.64.2.tar.gz"
    sha256 "d9c9bbbaf24b7faa791ea60581bc535b0a96c962f7ced314cfcd32392b919f6a"
  end

  resource "opentelemetry-instrumentation-cohere" do
    url "https://files.pythonhosted.org/packages/3f/74/7f6ca906c99f02819cb694c9a5ab45b232d7650561b74aa1ad6752997793/opentelemetry_instrumentation_cohere-0.64.2.tar.gz"
    sha256 "22448b6c0602b5678aa82a92dc3de2fd81d5b95923d2706cddf5495d73a43ded"
  end

  resource "opentelemetry-instrumentation-crewai" do
    url "https://files.pythonhosted.org/packages/2e/dc/68790fdb2cad315870e1d690977a620829db0d4093745dbfc2b02d0696ff/opentelemetry_instrumentation_crewai-0.64.2.tar.gz"
    sha256 "432c88b43651bc3bced8b936470d73c5481539c02704046b83080dadc7a8dba0"
  end

  resource "opentelemetry-instrumentation-google-generativeai" do
    url "https://files.pythonhosted.org/packages/c4/55/ac5abe4ae48df1403bf2a444d274ec9c6075e0e22a86d79e92a1e062a907/opentelemetry_instrumentation_google_generativeai-0.64.2.tar.gz"
    sha256 "a97528cf7808f3494b7547ed3d4dc77a4f4a09b5f01a68a00740eea41ef92730"
  end

  resource "opentelemetry-instrumentation-groq" do
    url "https://files.pythonhosted.org/packages/8a/98/2739ae2fb6ace9df208d5fb141b5e8b85ab684fe99b3efa631b8d1217ef0/opentelemetry_instrumentation_groq-0.64.2.tar.gz"
    sha256 "efee58eb0647857f60f571a9cf61f53bbbeb0040516958175d8b661c668e6d3a"
  end

  resource "opentelemetry-instrumentation-haystack" do
    url "https://files.pythonhosted.org/packages/fb/8c/cd2c3d74a9e88612a1015edb8fdc344d023d0ef44968d55d6aba99fdfd6f/opentelemetry_instrumentation_haystack-0.64.2.tar.gz"
    sha256 "050766707a334b673b12b853ea104ac89f78909b8e1f4ab45c777d0105bd824f"
  end

  resource "opentelemetry-instrumentation-lancedb" do
    url "https://files.pythonhosted.org/packages/12/79/cf1bde80e6c4eeb747abf7829caf8d2183e96774922b4c4cf9047d0a5a53/opentelemetry_instrumentation_lancedb-0.64.2.tar.gz"
    sha256 "e132deba061ba9f2d1d28149ff7a94d0edf4c4e170fec2f8965d0393ae462714"
  end

  resource "opentelemetry-instrumentation-langchain" do
    url "https://files.pythonhosted.org/packages/71/9c/d0857edd08167558e26fea6979ea074a3181163f4cb46dbc65502ae3249e/opentelemetry_instrumentation_langchain-0.64.2.tar.gz"
    sha256 "ff578e1c46ef8629995033310b2525e6b1ef35f6f1cdd467b3579a106425ed30"
  end

  resource "opentelemetry-instrumentation-litellm" do
    url "https://files.pythonhosted.org/packages/2c/c8/a4cec15f05720fc60c512cfa0e3ce6fb8457cf453bde361ea98ddc5d1081/opentelemetry_instrumentation_litellm-0.64.2.tar.gz"
    sha256 "74906eebf3d92c0ac6923d7ec40e6899a869949113e4e286fb42c76e5a7080dd"
  end

  resource "opentelemetry-instrumentation-llamaindex" do
    url "https://files.pythonhosted.org/packages/9c/94/fbd36eb5417833b4110a90b48c0c579dd56cfc473f56c66a138de0f65f82/opentelemetry_instrumentation_llamaindex-0.64.2.tar.gz"
    sha256 "6359c1ef528ddac6f75f57702efcc1b137219b8c0398403b0dfdbebb8425609f"
  end

  resource "opentelemetry-instrumentation-logging" do
    url "https://files.pythonhosted.org/packages/f5/41/54d51832dda2e8c3fe0a869b92e115d07aabae6d513653f1746f0633d452/opentelemetry_instrumentation_logging-0.67b2.tar.gz"
    sha256 "8735dc09f8e82decc7c02a84ea10d6492544ae9e9c102fd270c57614d56a08dc"
  end

  resource "opentelemetry-instrumentation-marqo" do
    url "https://files.pythonhosted.org/packages/83/88/fa56f1527bfe1eaa1c1d27b363e37cb2d7c62470126e02ac7e439eaa0e3a/opentelemetry_instrumentation_marqo-0.64.2.tar.gz"
    sha256 "82c1f13fc5fcc4e4808d85bfeab6a148982eb191568bdea27e01b5d75e65f89a"
  end

  resource "opentelemetry-instrumentation-mcp" do
    url "https://files.pythonhosted.org/packages/0c/b0/827adb47522ae95238e3f5249e82acaa32910dbeeb1602453e3b900b9fc9/opentelemetry_instrumentation_mcp-0.64.2.tar.gz"
    sha256 "a10757f2a8adb525d6473a3c2828327c6b9c800c000700b72855eb7d460a9f06"
  end

  resource "opentelemetry-instrumentation-milvus" do
    url "https://files.pythonhosted.org/packages/24/f5/966438ca1e57cb491526696d22ca055b11dee64a7a89d3da68968bab7b18/opentelemetry_instrumentation_milvus-0.60.0.tar.gz"
    sha256 "c69ab9f73913afad771a2a05bd44a1dea3ac9e6b63d55fac0f9d676e896bcfbd"
  end

  resource "opentelemetry-instrumentation-mistralai" do
    url "https://files.pythonhosted.org/packages/27/ae/24101b72161cd4752590ac7969f3d99a86715aa2845bdfb3295d55903f07/opentelemetry_instrumentation_mistralai-0.64.2.tar.gz"
    sha256 "23c616da231ba9acc1ee29be1db90feb1ea2056efb6ca78d231c85abe977d0c0"
  end

  resource "opentelemetry-instrumentation-ollama" do
    url "https://files.pythonhosted.org/packages/ff/1d/b44b723aeab5af8581373d5ad6dd9520c3d0d2fe490b3a4b8be3d63d35ee/opentelemetry_instrumentation_ollama-0.64.2.tar.gz"
    sha256 "2854fb73ae3dd863980c2bc4eeba61af0c4cd79a00f574ef6fc54f4234344811"
  end

  resource "opentelemetry-instrumentation-openai" do
    url "https://files.pythonhosted.org/packages/07/6d/95b2b29f0a0a599e86d6a47e04834b8f67448a30cbabad8a87c97962237f/opentelemetry_instrumentation_openai-0.64.2.tar.gz"
    sha256 "c5b53cbc724c6a6c9b283449bfbc3513def8c725d38186d3ee02166799b8526a"
  end

  resource "opentelemetry-instrumentation-openai-agents" do
    url "https://files.pythonhosted.org/packages/70/79/33f45de1ad1e5f8de5ea99c531f27f9044b99e45c9064f4a883f451300ec/opentelemetry_instrumentation_openai_agents-0.64.2.tar.gz"
    sha256 "4b8f7c6738f5b37a27583d14d4f416553b413aa1d25f1866270ed0bf95a0d7e9"
  end

  resource "opentelemetry-instrumentation-pinecone" do
    url "https://files.pythonhosted.org/packages/2a/70/9f6b1eca6535679f0438f9407b167ecaaa32e0094b1c4647e7ceeb561078/opentelemetry_instrumentation_pinecone-0.60.0.tar.gz"
    sha256 "23607a1d88a51216f6ed5db0fd59fc412e96274b9e02ae1dc68901357d09e39f"
  end

  resource "opentelemetry-instrumentation-qdrant" do
    url "https://files.pythonhosted.org/packages/d9/01/f0ba80ea7e9793334a87256e6ed8d6841c67a23affe7d61f37fa26883a95/opentelemetry_instrumentation_qdrant-0.64.2.tar.gz"
    sha256 "3dd5e5af559249c54afd12d0f8859ae12962f5cfb4a743855b54e3738bdca101"
  end

  resource "opentelemetry-instrumentation-redis" do
    url "https://files.pythonhosted.org/packages/3b/fe/980b4e84b37d1ba0c4eba5ed27fd598874432579af58b1e196445fe3f94d/opentelemetry_instrumentation_redis-0.67b2.tar.gz"
    sha256 "86f3ffebdf1a09c87ef4c20f86aa6f5cdf398f3aaf571d1cd030c7d2689b44a4"
  end

  resource "opentelemetry-instrumentation-replicate" do
    url "https://files.pythonhosted.org/packages/70/ba/bcff21dd29b54976e7e351f17a0030a22c65df6150cb38dd75b2714b7f1b/opentelemetry_instrumentation_replicate-0.64.2.tar.gz"
    sha256 "533c6e59d05f25f5ab03eff5a827bdad9bbaabff453c27b07492939a2446dc4a"
  end

  resource "opentelemetry-instrumentation-requests" do
    url "https://files.pythonhosted.org/packages/ff/67/708c48ef6d6bdb11500cf6b07ab3bf05b14eb85f191758899527a6429f97/opentelemetry_instrumentation_requests-0.67b2.tar.gz"
    sha256 "fa14b619acba5a0fa10279e6d7a2d0470b29c8c4d058e5b27530b9fa250eaa40"
  end

  resource "opentelemetry-instrumentation-sagemaker" do
    url "https://files.pythonhosted.org/packages/3b/d3/be601eae2726fe6432f2e89c3edd1d408935ca7f8d9e11b9d32e0c5d9ddf/opentelemetry_instrumentation_sagemaker-0.64.2.tar.gz"
    sha256 "a0298266a604da42ece8e74a9a2959635b4cd3c327a7ea814db981582d4a889d"
  end

  resource "opentelemetry-instrumentation-sqlalchemy" do
    url "https://files.pythonhosted.org/packages/fa/ce/9d76ba277652594209c06d744e14a5aaea69ae5fa95dd7f1d24419aab418/opentelemetry_instrumentation_sqlalchemy-0.67b2.tar.gz"
    sha256 "3606452308c8279f1a15796497053a8b2882e468abc2e446385d33084811bd34"
  end

  resource "opentelemetry-instrumentation-threading" do
    url "https://files.pythonhosted.org/packages/37/08/6bcea246587da8935558fe8f0b5439878ef8465c5da6cb6dd9a6570b29dd/opentelemetry_instrumentation_threading-0.67b2.tar.gz"
    sha256 "e4581598a53a669a647d752c3fa7b301268d42a2118d654e7e92109c4ba605b3"
  end

  resource "opentelemetry-instrumentation-together" do
    url "https://files.pythonhosted.org/packages/83/f8/5ef7bf8e14aa44e45cac50ee5a42d0215d481c9933d34d27134758096fab/opentelemetry_instrumentation_together-0.64.2.tar.gz"
    sha256 "d1e6144bd8320c572a8b75adbb33cebf3d31a21a0c3afba9ee390f2ab1f71487"
  end

  resource "opentelemetry-instrumentation-transformers" do
    url "https://files.pythonhosted.org/packages/24/d0/dcc2e422b5decf2dc2387ca234cdc76e01db35205c07c7890ea8dca46cd1/opentelemetry_instrumentation_transformers-0.64.2.tar.gz"
    sha256 "dd7fdf1006cdf55d53ea43d6e614c71011c298dd15e240e44e5c3969c9676512"
  end

  resource "opentelemetry-instrumentation-urllib3" do
    url "https://files.pythonhosted.org/packages/b9/e7/c4b06560a4e2ae5b8336c6813d50a9224d3eb2e9f30d806d910aeb3bdb3d/opentelemetry_instrumentation_urllib3-0.67b2.tar.gz"
    sha256 "2dd8f032c0c191966322738eaf50662b55b3bfc8e47f2d4c5e97e2e2932607a0"
  end

  resource "opentelemetry-instrumentation-vertexai" do
    url "https://files.pythonhosted.org/packages/ff/b8/ec70cc6f6f94a0c5e0160d094a49d380444d1979b3bad2d8451043b2cf32/opentelemetry_instrumentation_vertexai-0.64.2.tar.gz"
    sha256 "1f4f901852f18944b99347eca6771494d85e0525422a91a3b35d2d0c86168aad"
  end

  resource "opentelemetry-instrumentation-voyageai" do
    url "https://files.pythonhosted.org/packages/2e/9b/f40254d31a41f8eb271c65372ce15b363e5fbd0f8d61838c66f7cabcc36d/opentelemetry_instrumentation_voyageai-0.64.2.tar.gz"
    sha256 "dc23950e84e3fde11902d2044cea52f67a1b2c477fb62a79dae0b3de891281da"
  end

  resource "opentelemetry-instrumentation-watsonx" do
    url "https://files.pythonhosted.org/packages/6a/1c/8fb3dd1a0be2c2b1ff71bc201363b5e4fd0fa5124d119549d7be8dbdbe6d/opentelemetry_instrumentation_watsonx-0.64.2.tar.gz"
    sha256 "21a7e4517f504d63dad4b306096c2ce4a530546fae723a4afc138cae0883a794"
  end

  resource "opentelemetry-instrumentation-weaviate" do
    url "https://files.pythonhosted.org/packages/90/e0/67b56795678a6c9d661c118f14842d20f3a09f808dad6819b199c09cdd4c/opentelemetry_instrumentation_weaviate-0.64.2.tar.gz"
    sha256 "1259e028101a4d921decb46bc54aa5e71b8ea10adc741e4f87656d0d7f80bef5"
  end

  resource "opentelemetry-instrumentation-writer" do
    url "https://files.pythonhosted.org/packages/06/32/1fbdde56eb40e7f01716b75fd5e26940880047a483f2da3283dc9d3334ae/opentelemetry_instrumentation_writer-0.64.2.tar.gz"
    sha256 "fd32515c709a31759d5e3097e0ab0b292de6d2c18bd7f95f6e749ccd9ce9c9f0"
  end

  resource "opentelemetry-proto" do
    url "https://files.pythonhosted.org/packages/ac/b1/35cee3bff8946309e55c4833ca71783e8fb0bfe51806434befa72e486a41/opentelemetry_proto-1.46.2.tar.gz"
    sha256 "2e9a64b5c4ede462fd40fb652df83056ed2dd5b1f0635bc9558bb7363a39a3e9"
  end

  resource "opentelemetry-sdk" do
    url "https://files.pythonhosted.org/packages/9a/cc/44fc87fca6fb42087e4897e5cffa5064277b838b55e66a7cf1c6c9ccef0b/opentelemetry_sdk-1.46.2.tar.gz"
    sha256 "b7d4f1089b9ffcd76a786c3531a9b781bfa546204828fb154d6b5900bf62c8da"
  end

  resource "opentelemetry-semantic-conventions" do
    url "https://files.pythonhosted.org/packages/c7/23/48b8eaade2d11e6e72631fa1c6fec657fb9599a31336e6e6b7585d08a7b7/opentelemetry_semantic_conventions-0.67b2.tar.gz"
    sha256 "cdde2abfd9599c97a4bcf297a1554806e5b006f86e5213897ec6c14505bc4f90"
  end

  resource "opentelemetry-semantic-conventions-ai" do
    url "https://files.pythonhosted.org/packages/24/02/10aeacc37a38a3a8fa16ff67bec1ae3bf882539f6f9efb0f70acf802ca2d/opentelemetry_semantic_conventions_ai-0.5.1.tar.gz"
    sha256 "153906200d8c1d2f8e09bd78dbef526916023de85ac3dab35912bfafb69ff04c"
  end

  resource "opentelemetry-util-http" do
    url "https://files.pythonhosted.org/packages/34/1c/627fba82929458ec817ac0ff971da77d34b77105c35fd574c7f56f2452b9/opentelemetry_util_http-0.67b2.tar.gz"
    sha256 "eed670c937cdc3627435a3f7890cbeb8b2038ae2a6d5af63f070c3b741da09ca"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "pathable" do
    url "https://files.pythonhosted.org/packages/66/f3/5a20387de9bcd0607871bfc2198ee0e15836da7baa4592ccd7f24c27c986/pathable-0.6.0.tar.gz"
    sha256 "6404b8b82aef5ff0fd478934137128b99b12212ba35afdde5525ca4f8388ea58"
  end

  resource "pathspec" do
    url "https://files.pythonhosted.org/packages/5a/82/42f767fc1c1143d6fd36efb827202a2d997a375e160a71eb2888a925aac1/pathspec-1.1.1.tar.gz"
    sha256 "17db5ecd524104a120e173814c90367a96a98d07c45b2e10c2f3919fff91bf5a"
  end

  resource "pdm-backend" do
    url "https://files.pythonhosted.org/packages/fc/d5/a82f533ed51f91a2183faf67a1fcb3b759615ffeca95d05b3e7648bf84bf/pdm_backend-2.5.0.tar.gz"
    sha256 "7953b994563d3151755e3364b9d0cfe817ed0eaecdf27c8f777f412d26bcd98a"
  end

  resource "pdm-pep517" do
    url "https://files.pythonhosted.org/packages/43/42/5c8818b70fc4b25c99e56aeeb3484ede076114c8a0772675b44a3b7891cc/pdm-pep517-1.1.4.tar.gz"
    sha256 "7f49121e70b42dca296fac962210dd2da07a39575fc5673137ad661633b2cf3f"
  end

  resource "pillow" do
    url "https://files.pythonhosted.org/packages/ce/a4/9cc30690a394a8305e8be4c9036aa16d0dfddadd09079860b582f562496d/pillow-13.0.0.tar.gz"
    sha256 "cdcd1ba258178f7356d74170c9a81ba4eab6a5d55748bc402a5a2a6fe6be3510"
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

  resource "poetry-dynamic-versioning" do
    url "https://files.pythonhosted.org/packages/e0/93/f3a3c09fef7af21da988466dcb0ba697f6ca6f485fbc378ead0325d84f27/poetry_dynamic_versioning-1.10.2.tar.gz"
    sha256 "59ab9a0c05702bfcd42f11f8867a6906f685934cbbe897f6e15fe847ff3bd78e"
  end

  resource "prompt-toolkit" do
    url "https://files.pythonhosted.org/packages/7d/ea/39b988c938f75cb75d7045b5c69f8bfed47ee2152c8837fb403de29d6fb8/prompt_toolkit-3.0.53.tar.gz"
    sha256 "9ec8a0ad96d5c56148b3f914aa79c1564c3fde5d2e6b876e7bc327e353cf8fa6"
  end

  resource "propcache" do
    url "https://files.pythonhosted.org/packages/b3/9a/9fbf4e4ec0c2d7f1c32519fff782ef467859b8faa9fbc5331a96f6395d43/propcache-0.5.4.tar.gz"
    sha256 "ff6b113f50bc066a698db5d944d2c6dc7507168dd3341e255a8892fd0715a558"
  end

  resource "protobuf" do
    url "https://files.pythonhosted.org/packages/09/7c/fce343fae4aba7b09f027d29c98eb005dc464f7ba12eb3b6b43187c3a178/protobuf-7.37.1.tar.gz"
    sha256 "31850dc4fd9169be656bcf8f02821cf58f952e50470e5d528490e07d0cdf6019"
  end

  resource "psutil" do
    url "https://files.pythonhosted.org/packages/aa/c6/d1ddf4abb55e93cebc4f2ed8b5d6dbad109ecb8d63748dd2b20ab5e57ebe/psutil-7.2.2.tar.gz"
    sha256 "0746f5f8d406af344fd547f1c8daa5f5c33dbc293bb8d6a16d80b4bb88f59372"
  end

  resource "py-key-value-aio" do
    url "https://files.pythonhosted.org/packages/ca/99/c346e3474853801ec5ecf4c3ee60cfc6060327ebc31424df4e346620dde4/py_key_value_aio-0.4.6.tar.gz"
    sha256 "267c03c3e24cb99d3097612f8a5cfd8e11785c6a2975e272db0e303ea1850bfd"
  end

  resource "pybind11" do
    url "https://files.pythonhosted.org/packages/76/f3/95b0f40b31df41dbfe6bb0857419c9442c15839cbac4796f1c26ae0b6081/pybind11-3.1.0.tar.gz"
    sha256 "a1cc06b524ab3edca51f8ad3895f9c4fa20b8b19283173dff4ae781449dc9639"
  end

  resource "pycparser" do
    url "https://files.pythonhosted.org/packages/cb/27/eeb9f307bf07060f3d9f9aa0fb8c15b01bdfded0a941e4b2719c7f94cacd/pycparser-3.12.tar.gz"
    sha256 "f03387877eab82ce01bbdfd0ba7252ee55a90b1c708d5129e2ce915475cf1db6"
  end

  resource "pydantic" do
    url "https://files.pythonhosted.org/packages/8e/25/3ec212432a6031b65f043eaca9c820ddf87c0d0aa330023e64f79fcb5db6/pydantic-2.14.4.tar.gz"
    sha256 "7c19f1d46f8accf55a4617a6116e1ade64840870f397b846a2c53fb9019414ba"
  end

  resource "pydantic-core" do
    url "https://files.pythonhosted.org/packages/fb/63/0ceb815a7762576027ce388544c573d440574f95afb1302a2496b96db548/pydantic_core-2.50.5.tar.gz"
    sha256 "1e740886083ff95530d694e6a3f09ed914bcf92a496d16acd307c6c3484fc36d"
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

  resource "pyperclip" do
    url "https://files.pythonhosted.org/packages/e8/52/d87eba7cb129b81563019d1679026e7a112ef76855d6159d24754dbd2a51/pyperclip-1.11.0.tar.gz"
    sha256 "244035963e4428530d9e3a6101a1ef97209c6825edab1567beac148ccc1db1b6"
  end

  resource "python-dateutil" do
    url "https://files.pythonhosted.org/packages/18/39/b3927f3616f6223832f9b760e4208e8a7c7e1dea2b4d9ad7d32a5d214c3a/python_dateutil-4.0.0.tar.gz"
    sha256 "d7295ff14fdc0f92f662100bfb6c551d160ca090f2939f1ec5b9794265c03f06"
  end

  resource "python-dotenv" do
    url "https://files.pythonhosted.org/packages/82/6c/4ad2b1fd498588b670e69dede1e18e9e12674789105b7bf0e373abbd06f2/python_dotenv-1.2.5.tar.gz"
    sha256 "1167a9181eac99aaee333b23145ef2c9c4f616bb079738aa7f4ccd2bbcaac245"
  end

  resource "python-engineio" do
    url "https://files.pythonhosted.org/packages/da/f3/b149c67672ae4297bb48a4c54040f84fc90654eee842ad52d86ec1a73ee1/python_engineio-4.16.0.tar.gz"
    sha256 "5a05a74e30a2d62a5c0a6cf95a94561c3729c788593f02b193da49ea839a0a00"
  end

  resource "python-multipart" do
    url "https://files.pythonhosted.org/packages/fa/17/7e96d50b03f937bdd5702269da3c680d4fcd483f29d7caa6a38696332743/python_multipart-0.0.37.tar.gz"
    sha256 "fb853e2f2e160cd6139a296c638bb656ab78c5fd37ae07b73e50801b7d936808"
  end

  resource "python-sbom-backend" do
    url "https://files.pythonhosted.org/packages/d7/6a/9751679fadb651ca4566fef14e5c7edad316ef885e6f5f5a089c4ffc5ba6/python_sbom_backend-0.1.2.tar.gz"
    sha256 "2c84213b403651550fe36053b90ef825346d20d69f93f56e835950b824bf13e4"
  end

  resource "python-socketio" do
    url "https://files.pythonhosted.org/packages/76/32/d21f690e28c97805b2aff6696793487640b63d20170b927558cf8908dc08/python_socketio-5.20.0.tar.gz"
    sha256 "095733dc7d6812ca26befdcaba3972c54c882675fd2bfc428cc6e66bbbe38194"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
    sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
  end

  resource "questionary" do
    url "https://files.pythonhosted.org/packages/f6/45/eafb0bba0f9988f6a2520f9ca2df2c82ddfa8d67c95d6625452e97b204a5/questionary-2.1.1.tar.gz"
    sha256 "3d7e980292bb0107abaa79c68dd3eee3c561b83a0f89ae482860b181c8bd412d"
  end

  resource "referencing" do
    url "https://files.pythonhosted.org/packages/22/f5/df4e9027acead3ecc63e50fe1e36aca1523e1719559c499951bb4b53188f/referencing-0.37.0.tar.gz"
    sha256 "44aefc3142c5b842538163acb373e24cce6632bd54bdb01b21ad5863489f50d8"
  end

  resource "regex" do
    url "https://files.pythonhosted.org/packages/ea/c3/93184f4accc22cb9d081fc298483da4d2d8be22c546933b423d806fef0e5/regex-2026.12.25.tar.gz"
    sha256 "2a8f5a70259819ff8c10f2065eb28219e9ae30b2faffd85282203d331636bc4f"
  end

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"
  end

  resource "rich" do
    url "https://files.pythonhosted.org/packages/c0/8f/0722ca900cc807c13a6a0c696dacf35430f72e0ec571c4275d2371fca3e9/rich-15.0.0.tar.gz"
    sha256 "edd07a4824c6b40189fb7ac9bc4c52536e9780fbbfbddf6f1e2502c31b068c36"
  end

  resource "rich-rst" do
    url "https://files.pythonhosted.org/packages/cf/0e/faf7c7e36630561e3e9611730c47510cd972dd5fde8f95941ff78f76accd/rich_rst-2.2.0.tar.gz"
    sha256 "b1e6a67f8f694a6f36035624bf73e2b1a0a4be13edaf3ba5e654d9758b61073a"
  end

  resource "rpds-py" do
    url "https://files.pythonhosted.org/packages/df/04/a77c9b884034402146cfca306ee4d350f2d42551f21a4b8a31a51755f740/rpds_py-2026.12.2.tar.gz"
    sha256 "25ef24f80492d603a231817ccbbb31c89807cc871b4cc092f326eb16d2682f81"
  end

  resource "s3transfer" do
    url "https://files.pythonhosted.org/packages/47/f9/03a60ad391a66115dd45ffc4b34195d472db5722918aef9e097714fa05e4/s3transfer-0.19.5.tar.gz"
    sha256 "7678443a7355e24cf8ccd23626211aa95080518465c5a89e8b2e74e3989e40bb"
  end

  resource "scikit-build-core" do
    url "https://files.pythonhosted.org/packages/04/59/276828dd7f3628a4df0080838e8f4090c28ae1afaa631a631db525271a19/scikit_build_core-1.2.1.tar.gz"
    sha256 "551b512ec95dcaf83d9b7cbdbf75f3c48a32f957a0c276a278acbe026c1639d3"
  end

  resource "secretstorage" do
    url "https://files.pythonhosted.org/packages/1c/03/e834bcd866f2f8a49a85eaff47340affa3bfa391ee9912a952a1faa68c7b/secretstorage-3.5.0.tar.gz"
    sha256 "f04b8e4689cbce351744d5537bf6b1329c6fc68f91fa666f60a380edddcd11be"
  end

  resource "semantic-version" do
    url "https://files.pythonhosted.org/packages/7d/31/f2289ce78b9b473d582568c234e104d2a342fd658cc288a7553d83bb8595/semantic_version-2.10.0.tar.gz"
    sha256 "bdabb6d336998cbb378d4b9db3a4b56a1e3235701dc05ea2690d9a997ed5041c"
  end

  resource "setuptools" do
    url "https://files.pythonhosted.org/packages/70/b3/c19426f783614d625699a4b247faf628ea9ab1db228674491767b417f9e1/setuptools-84.2.1.tar.gz"
    sha256 "3ff8b3b5492a0aa66960f4419365a86b84e013070d4313e4d4a6894f5d64d6bc"
  end

  resource "setuptools-rust" do
    url "https://files.pythonhosted.org/packages/e0/16/250584d5e4838b75d6475a07a89bacb2f36272d97314f68fd1e895d38831/setuptools_rust-1.14.0.tar.gz"
    sha256 "506bcfa4431dfdc864b669e254c5573e309adce30802b2c41a736804d0450135"
  end

  resource "setuptools-scm" do
    url "https://files.pythonhosted.org/packages/85/d8/fc143f88819ccf10ba2388ba86732ee2de193e578234e25a783f6cc14bf7/setuptools_scm-10.3.4.tar.gz"
    sha256 "a69f28bfc245608781205e912faae437c2b2165773afa4e7b979d77447a69dd2"
  end

  resource "shellingham" do
    url "https://files.pythonhosted.org/packages/58/15/8b3609fd3830ef7b27b655beb4b4e9c62313a4e8da8c676e142cc210d58e/shellingham-1.5.4.tar.gz"
    sha256 "8dbca0739d487e5bd35ab3ca4b36e11c4078f3a234bfce294b0a0291363404de"
  end

  resource "simple-websocket" do
    url "https://files.pythonhosted.org/packages/af/df/76433782c3a01353f80d834a45b403d63cffdcaf6330636099b4e32a6c99/simple_websocket-1.3.1.tar.gz"
    sha256 "2677e5cb6046e77772aa4b286a6fafb05cadbcf62f260b9115d62990ee866682"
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

  resource "syncer" do
    url "https://files.pythonhosted.org/packages/8d/dd/d4dd75843692690d81f0a4b929212a1614b25d4896aa7c72f4c3546c7e3d/syncer-2.0.3.tar.gz"
    sha256 "4340eb54b54368724a78c5c0763824470201804fe9180129daf3635cb500550f"
  end

  resource "tenacity" do
    url "https://files.pythonhosted.org/packages/82/9e/497c1c8ebe5a5b5d1d4a7511aea22c0bb1a97e3170d98abdef0e1b34265a/tenacity-9.2.1.tar.gz"
    sha256 "a606b5c808d0cded4a359d5b9932d867ff2a6a6b64d37350260fd01bbdf83839"
  end

  resource "tiktoken" do
    url "https://files.pythonhosted.org/packages/66/62/167a842aa0429d45f5e797354fd4343a96f6043d67d0513c675c7b8d36e6/tiktoken-0.14.0.tar.gz"
    sha256 "231dec90efcdccf1b565a1416107736f1e09b1a08fe736ef9d6363e626d03874"
  end

  resource "tokenizers" do
    url "https://files.pythonhosted.org/packages/e0/7c/2cabb2174e772636683008f2c5621949b645da7d303c596589e84516a184/tokenizers-0.23.3.tar.gz"
    sha256 "cded33237c77caeef62944d32aa9a7ef42bdce2b3497e18d137e072a8c4be438"
  end

  resource "tomli" do
    url "https://files.pythonhosted.org/packages/b0/78/9ad63712633ed3ab5cc1a648d863d7e7da371e9425e209555a0fe711b695/tomli-2.5.0.tar.gz"
    sha256 "264507556cd8b8c8e7c6ee037cdf443a463f03f4c958e57195e3d369711b8ff6"
  end

  resource "tomlkit" do
    url "https://files.pythonhosted.org/packages/c9/85/4a7c68111c057a6498f5bc721ef93b388b420bb31d7020759f18a5f0c2ec/tomlkit-0.15.3.tar.gz"
    sha256 "b3c3020ec1a4bd469d12e31fb4da938e7f6ba758cdbec3fd9047db63120eaf81"
  end

  resource "tqdm" do
    url "https://files.pythonhosted.org/packages/68/5d/76f17d96e65e5f163a14e16be5e52e6b86aab549c9fd36a016e731256081/tqdm-4.70.2.tar.gz"
    sha256 "ade66c02b42aad5b97ae4ac56d6a3811e1bba404be081ae325e95d510f39079c"
  end

  resource "traceloop-sdk" do
    url "https://files.pythonhosted.org/packages/b2/48/14c69e66d10ccbaf86336c771f441a1446ed8e6c63ab2f13bb8c2d982ed0/traceloop_sdk-0.64.2.tar.gz"
    sha256 "1a1ad573be4666de9f79bd6b076294d881bed910d0e35dce0ce7cf2286ff6842"
  end

  resource "trove-classifiers" do
    url "https://files.pythonhosted.org/packages/bf/93/af436dfaa845cab5d96f0adbc1e4f3730532d37fa249e4eb796fb1d7fc82/trove_classifiers-2026.9.21.13.tar.gz"
    sha256 "0a9ebc8d4e2f3e8a22848c5258033035bec17a3012ac3fea16dbaa764489eb71"
  end

  resource "truststore" do
    url "https://files.pythonhosted.org/packages/ee/9f/c5201d42a484c061e528825fc8e2d565f5abd50a4ced6fb7d29c4ec99b2b/truststore-0.10.5.tar.gz"
    sha256 "30d36967ccaded5cbb38d602c433f53600036c79d502f4533a49b60a03bbefcd"
  end

  resource "typer" do
    url "https://files.pythonhosted.org/packages/a8/84/3551659d0d3d54c329b8ac35754c17e4e1270f59910c2c1e5a13f7366d29/typer-0.29.5.tar.gz"
    sha256 "10a9806f2b03a5579ab2ebce39c5daba9c268b61b1a3e485db040ea0e1342e68"
  end

  resource "typing-extensions" do
    url "https://files.pythonhosted.org/packages/f6/cc/6253133b5bb138fc3306cebfbda2c520f545d36b5be2c7255cc528bb45d6/typing_extensions-4.16.0.tar.gz"
    sha256 "dc983d19a509c94dba722ee6abd33940f7c05a89e243c47e907eb4db6f1a43e5"
  end

  resource "typing-inspect" do
    url "https://files.pythonhosted.org/packages/dc/74/1789779d91f1961fa9438e9a8710cdae6bd138c80d7303996933d117264a/typing_inspect-0.9.0.tar.gz"
    sha256 "b23fc42ff6f6ef6954e4852c1fb512cdd18dbea03134f91f856a95ccc9461f78"
  end

  resource "typing-inspection" do
    url "https://files.pythonhosted.org/packages/ff/50/0195198eb1d75bab716bb0a813abea4cc394bfa17a92a189f021a34859af/typing_inspection-0.4.5.tar.gz"
    sha256 "7f16c411e7930dc79596d42ab44672a3fe5f60eb34b781a1647e7872363120c7"
  end

  resource "tzdata" do
    url "https://files.pythonhosted.org/packages/7a/29/6a1391d31cd00ff9e927215a224a880e1e84e826b64ba80a499e51c074d8/tzdata-2026.6.tar.gz"
    sha256 "85d2cd9c09f81f0bb29db27759fc83af4f1e620efb814f8c5bf8b4cc4feece6d"
  end

  resource "uncalled-for" do
    url "https://files.pythonhosted.org/packages/de/e9/59de6d87b41bf76f2a9ce5cd750bfd977312f2a831b78b142ef95f431487/uncalled_for-0.7.0.tar.gz"
    sha256 "4ab3b32a9467a947597ca1435636b1238e658b6c7a61639e1a2c11f9b3130070"
  end

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/d4/a4/bbf89623456fed491a6620fb1983795ae40d3bdd29baa3816895f4047240/urllib3-2.8.1.tar.gz"
    sha256 "e7d3300530d62cdca7358781619e2d9ec169098e948ec0a2c5bef45b652f6b95"
  end

  resource "uv-build" do
    url "https://files.pythonhosted.org/packages/d5/11/0b7578c100f50d0879c76695d8a5df481f74cb46b11862bfed564c49c8ec/uv_build-0.14.0.tar.gz"
    sha256 "7dde1268624cdb440aee5c56b601527db31c85eb5b8fd58de68fa80d75121c61"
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

  resource "watchfiles" do
    url "https://files.pythonhosted.org/packages/b3/68/e6aa0b77d217b31f8f486ec0cdfe5e00e6e38dc0be657e7d85819b9faf0a/watchfiles-1.3.0.tar.gz"
    sha256 "99aee4a07847c06820765fd7b1b49ceac4f3f711ccb7d104655a33231de1c207"
  end

  resource "wcwidth" do
    url "https://files.pythonhosted.org/packages/26/a7/47de4acf6d05145685a9c8ac9de666af935a1cf491197e8add76d4c4f21d/wcwidth-0.9.6.tar.gz"
    sha256 "17ed780897b9dcc95eb71324425b2bc0500a6f4d4f2461db6ac4fd212daa3f3c"
  end

  resource "websockets" do
    url "https://files.pythonhosted.org/packages/75/79/590c5f0cc7d1661195aeefccb0e342b79f4c77d368d526d028821a390332/websockets-17.4.tar.gz"
    sha256 "09d3939b70df0c8ad2da145ebd50978bccaee1d565e838b0e7921a34d38571eb"
  end

  resource "wrapt" do
    url "https://files.pythonhosted.org/packages/9c/b0/f752d19e1e83ab8bd64aeccfde32ff086aee3ef08520f7340b69a8d0a4d2/wrapt-2.5.2.tar.gz"
    sha256 "551cb49e88b3722faad780303833bc4fa70685fb1773270fb98b40d39d9fddbf"
  end

  resource "wsproto" do
    url "https://files.pythonhosted.org/packages/c7/79/12135bdf8b9c9367b8701c2c19a14c913c120b882d50b014ca0d38083c2c/wsproto-1.3.2.tar.gz"
    sha256 "b86885dcf294e15204919950f666e06ffc6c7c114ca900b060d6e16293528294"
  end

  resource "yarl" do
    url "https://files.pythonhosted.org/packages/75/16/e8be8e2fb175bbf41a0680381a319f1199fae256588241a2ac8677eafb49/yarl-1.25.1.tar.gz"
    sha256 "03dd38de09bc213e9a8b29761eec33ee1d5318dac0e49d8af36e4d27830e23a7"
  end

  resource "zipp" do
    url "https://files.pythonhosted.org/packages/18/05/ba1458dee0ac485b2a01071c1b88f5199fe878a485df482e10e1ef2205cc/zipp-4.1.2.tar.gz"
    sha256 "cf474b90b07ea932637e17c6b9479de2b2882900b0d311bdaf4f5c000a15a97f"
  end

  deny_network_access!

  def fetch
    # maturin/PyO3 run offline `cargo metadata`, which needs crates for all targets.
    resource("hf-xet").stage { cd("hf_xet") { system "cargo", "fetch", "--locked" } }
    # The tiktoken sdist does not ship Cargo.lock.
    resource("tiktoken").stage { system "cargo", "fetch" }
    resource("tokenizers").stage { cd("bindings/python") { system "cargo", "fetch", "--locked" } }
    %w[caio cryptography fastuuid jiter pydantic-core rpds-py uv-build watchfiles].each do |name|
      resource(name).stage { system "cargo", "fetch", "--locked" }
    end
  end

  def install
    build_resources = %w[
      flit-core coherent-licensed packaging pathspec pdm-backend pdm-pep517 poetry-core dunamai pkgconfig
      python-sbom-backend setuptools calver cython markupsafe jinja2 pycparser cffi semantic-version tomlkit
      poetry-dynamic-versioning trove-classifiers uv-build vcs-versioning setuptools-scm flit-scm pluggy
      hatchling expandvars hatch-fancy-pypi-readme hatch-vcs scikit-build-core pybind11 setuptools-rust
      uv-dynamic-versioning
    ]

    ENV.append_path "PYTHONPATH", formula_opt_prefix("maturin")/Language::Python.site_packages("python3.13")
    ENV.prepend_path "PATH", libexec/"bin"
    ENV["CARGO_NET_OFFLINE"] = "true"
    ENV["OPENSSL_DIR"] = formula_opt_prefix("openssl@4")
    ENV["OPENSSL_NO_VENDOR"] = "1"
    # Cython is only a build tool for pyyaml and the aio-libs extensions; skip compiling Cython itself.
    ENV["NO_CYTHON_COMPILE"] = "true"
    # The SBOM hook of filelock's build backend needs a package that its metadata does not declare.
    ENV["PYTHON_SBOM_DISABLE"] = "1"

    # Chainlit 2.12 refuses to start with the old MCP settings, which let visitors run commands on this machine.
    # Allow only the MCP server that the web interface connects to by default.
    # TODO: Remove when upstream migrates its settings: https://github.com/ATH-MaaS/Pixelle-MCP
    old_settings = /^\[features\.mcp\.sse\]\n.*?^    allowed_executables = [^\n]*\n/m
    inreplace "pixelle/.chainlit/config.toml", old_settings, <<~TOML
      [features.mcp.user_servers]
          enabled = true
          allowed_urls = ["http://localhost:9004/pixelle/mcp"]
    TOML
    # FastMCP 3 renamed this option.
    # TODO: Remove when upstream supports FastMCP 3: https://github.com/ATH-MaaS/Pixelle-MCP
    inreplace "pixelle/mcp_core.py", "on_duplicate_tools=", "on_duplicate="

    venv = virtualenv_create(libexec, "python3.13")
    build_resources.each do |name|
      venv.pip_install resource(name), build_isolation: false
    end

    # `tokenizers` and `hf-xet` build PyO3 extensions through maturin.
    ENV.append_to_rustflags "-C link-arg=-Wl,-undefined,dynamic_lookup"

    venv.pip_install resources.reject { |r| build_resources.include?(r.name) || r.name == "hf-xet" },
                     build_isolation: false
    resource("hf-xet").stage do
      # Only the assembler needs crypto instructions, and AWS-LC's jitter entropy must not be optimized.
      cflags = ENV["CFLAGS"]
      cflags = "#{cflags} -Wa,-march=armv8-a+crypto" if OS.linux? && Hardware::CPU.arm?
      with_env(CFLAGS: cflags) do
        ENV.O0 { venv.pip_install Pathname.pwd, build_isolation: false }
      end
    end
    venv.pip_install_and_link buildpath, build_isolation: false
  end

  test do
    output = shell_output("#{bin}/pixelle status")
    assert_match "Pixelle Version: #{version}", output
    assert_match "Checking Pixelle MCP service status...", output

    # Chainlit rejects outdated settings on import. The application writes next to its own code, so use a copy.
    cp_r libexec/Language::Python.site_packages("python3.13")/"pixelle", testpath
    ENV["LITELLM_LOCAL_MODEL_COST_MAP"] = "True"
    ENV["OLLAMA_MODELS"] = "test"
    system libexec/"bin/python", "-c", <<~PYTHON
      import asyncio
      from pixelle.main import app
      from pixelle.mcp_core import mcp
      from chainlit.config import config
      from fastmcp import Client
      from cryptography.fernet import Fernet
      from PIL import features
      from starlette.testclient import TestClient

      assert all(features.check(name) for name in ("jpg", "webp", "zlib"))
      key = Fernet(Fernet.generate_key())
      assert key.decrypt(key.encrypt(b"homebrew")) == b"homebrew"
      assert config.ui.name == "Pixelle MCP"
      assert config.features.mcp.user_servers.allowed_urls == ["http://localhost:9004/pixelle/mcp"]

      client = TestClient(app, base_url="http://localhost:9004")
      assert client.get("/login").status_code == 200
      # Starlette must reject a form with more than 1,000 fields.
      form = {f"field{number}": "value" for number in range(1001)}
      assert client.post("/login", data=form).status_code == 400

      async def tool_names():
          async with Client(mcp) as session:
              return {tool.name for tool in await session.list_tools()}

      assert "save_workflow_tool" in asyncio.run(tool_names())
    PYTHON
    system "python3.13", "-m", "pip", "--python=#{libexec}/bin/python", "check"
  end
end
