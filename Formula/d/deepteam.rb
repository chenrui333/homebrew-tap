class Deepteam < Formula
  include Language::Python::Virtualenv

  desc "LLM Red Teaming Framework"
  homepage "https://github.com/confident-ai/deepteam"
  url "https://files.pythonhosted.org/packages/55/1b/d656c68c49c1d33585b9e83564e678057a978c2545c64801c320f4eb5119/deepteam-1.0.10.tar.gz"
  sha256 "aad9a3c8bd6cdcb5b34987bcb0f0107b5071ae0bd8392c0fa6790111ced3806b"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "cac5790d4a345f6a2c1d2883d9dc18c06de7ec5bf3fe3b014362cc0a5ec3a498"
    sha256 cellar: :any, arm64_tahoe:   "9942ac40b2a1182409283cef9df34cf6578bbb6e690f54f5163eaf80d4c60c57"
    sha256 cellar: :any, arm64_sequoia: "a10018a9f936b777aa7401ebd1fcea13b2fca2c9f3f3a568e4964525cf6d36ae"
    sha256 cellar: :any, arm64_linux:   "6dd9493a4e9150c3434bc072160112c0891ec0292ce51bfbebb2117553851db3"
    sha256 cellar: :any, x86_64_linux:  "def0341ad383c998f0d86360fcc4525885b97b5419f4bcd5b8e730a160475097"
  end

  depends_on "maturin" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build # for jiter and pydantic-core
  depends_on "certifi" => :no_linkage
  depends_on "libyaml"
  depends_on "python@3.13"

  # Core's Pydantic extension targets Python 3.14; Deepteam still requires Python <3.14.
  # deepteam imports sentry_sdk without requiring it.
  # click, jinja2, mdurl, truststore and typing-extensions reject newer releases of flit-core.
  pypi_packages exclude_packages: "certifi",
                extra_packages:   %w[
                  calver cython dunamai expandvars flit-core==3.12.0 hatch-fancy-pypi-readme hatch-vcs
                  hatchling jinja2 markupsafe packaging pathspec pdm-backend pkgconfig pluggy poetry-core
                  sentry-sdk setuptools setuptools-scm tomlkit trove-classifiers uv-dynamic-versioning
                  vcs-versioning wheel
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

  resource "asgiref" do
    url "https://files.pythonhosted.org/packages/e0/6c/cb87463087e9cc840499d7ade44a0be35970ee6af4f2ec28d4237d5174e3/asgiref-3.14.0.tar.gz"
    sha256 "3304fce373d20fcfe5aa986f489e93981e8ef83a002c6fa2525d7a549048f928"
  end

  resource "attrs" do
    url "https://files.pythonhosted.org/packages/9a/8e/82a0fe20a541c03148528be8cac2408564a6c9a0cc7e9171802bc1d26985/attrs-26.1.0.tar.gz"
    sha256 "d03ceb89cb322a8fd706d4fb91940737b6642aa36998fe130a9bc96c985eff32"
  end

  resource "backoff" do
    url "https://files.pythonhosted.org/packages/47/d7/5bbeb12c44d7c4f2fb5b56abce497eb5ed9f34d85701de869acedd602619/backoff-2.2.1.tar.gz"
    sha256 "03f829f5bb1923180821643f8753b0502c3b682293992485b0eef2807afa5cba"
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
    url "https://files.pythonhosted.org/packages/bb/63/f9e1ea081ce35720d8b92acde70daaedace594dc93b693c869e0d5910718/click-8.3.3.tar.gz"
    sha256 "398329ad4837b2ff7cbe1dd166a4c0f8900c3ca3a218de04466f38f6497f18a2"
  end

  resource "confident-trace" do
    url "https://files.pythonhosted.org/packages/4a/e0/d015e807194376d180f403bf4e572fd6d3c2a9e38e727a40666eb10d4714/confident_trace-0.1.16.tar.gz"
    sha256 "391dc5204addb429237ab297bad2c7be3152f1ce6c21ddd3c01c9c892d07b3a1"
  end

  resource "cython" do
    url "https://files.pythonhosted.org/packages/98/de/dff7f5fcfd06a947b16bbd66568e3e8f291cd9a17c35fd04b43b5a7ad3bf/cython-3.3.2.tar.gz"
    sha256 "e789d9fd939b74fb8c572fc2b689e3b14bd141ba95243693a546064c8179a1d3"
  end

  resource "deepeval" do
    url "https://files.pythonhosted.org/packages/a3/da/b59bd58e0de0cac4f5322b995082d31975b25b792b6e74bfe88725042c94/deepeval-4.3.7.tar.gz"
    sha256 "827fb0a3b8030f3c000ca65c2a3a770aa3a0d9397d534a937589d09db33cf398"
  end

  resource "distro" do
    url "https://files.pythonhosted.org/packages/fc/f8/98eea607f65de6527f8a2e8885fc8015d3e6f5775df186e443e0964a11c3/distro-1.9.0.tar.gz"
    sha256 "2fa77c6fd8940f116ee1d6b94a2f90b13b5ea8d019b98bc8bafdcabcdd9bdbed"
  end

  resource "dunamai" do
    url "https://files.pythonhosted.org/packages/18/82/51a4e2ed9a7fef19888e5e0ba9a493c8f1878ab89b10b05cc9564b4f5df8/dunamai-1.26.5.tar.gz"
    sha256 "b1435d8d2b0aceef240cde8e8f6ba910e85b1aa0e22fa9e21454d2d22fb0a89c"
  end

  resource "execnet" do
    url "https://files.pythonhosted.org/packages/bf/89/780e11f9588d9e7128a3f87788354c7946a9cbb1401ad38a48c4db9a4f07/execnet-2.1.2.tar.gz"
    sha256 "63d83bfdd9a23e35b9c6a3261412324f964c2ec8dcd8d3c6916ee9373e0befcd"
  end

  resource "expandvars" do
    url "https://files.pythonhosted.org/packages/9c/64/a9d8ea289d663a44b346203a24bf798507463db1e76679eaa72ee6de1c7a/expandvars-1.1.2.tar.gz"
    sha256 "6c5822b7b756a99a356b915dd1267f52ab8a4efaa135963bd7f4bd5d368f71d7"
  end

  resource "flit-core" do
    url "https://files.pythonhosted.org/packages/69/59/b6fc2188dfc7ea4f936cd12b49d707f66a1cb7a1d2c16172963534db741b/flit_core-3.12.0.tar.gz"
    sha256 "18f63100d6f94385c6ed57a72073443e1a71a4acb4339491615d0f16d6ff01b2"
  end

  resource "frozenlist" do
    url "https://files.pythonhosted.org/packages/2d/f5/c831fac6cc817d26fd54c7eaccd04ef7e0288806943f7cc5bbf69f3ac1f0/frozenlist-1.8.0.tar.gz"
    sha256 "3ede829ed8d842f6cd48fc7081d7a41001a56f1f38603f9d49bf3020d59a31ad"
  end

  resource "googleapis-common-protos" do
    url "https://files.pythonhosted.org/packages/62/b6/bc095b23a3e0d978e75c8c18cabe4c11f791837410670e4486f0d539bfba/googleapis_common_protos-1.76.0.tar.gz"
    sha256 "71db0e44a1d4c2dd024ebad44ca67129cc1e2892e4861df466764749d5ef8642"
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

  resource "httpcore2" do
    url "https://files.pythonhosted.org/packages/b0/7d/326e14a6cefea596280dabd176cdd5c3dc81eb26e5df68105b74c6015661/httpcore2-2.18.2.tar.gz"
    sha256 "a794e9d7aecebfa87b67cb0d1b4db07eb307ffb7775c6c95c7f9de2e7b1c791d"
  end

  resource "httpx2" do
    url "https://files.pythonhosted.org/packages/87/14/df83a1a4c537d28c33ad5aaa023e3bfb8d30ba362b11786c13e3424dcf82/httpx2-2.18.2.tar.gz"
    sha256 "2efbda213d2f2d3dc92516b7269b18f038fde2abdaaec9a57f14fa169fee22db"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/f4/93/83426e4c44739bb1a111a50d9bbb4a6153da9626b0a662a5abf646d95a02/idna-3.22.tar.gz"
    sha256 "136575f565152762663bf6bd8c7f11b78fc2e31c9b7bc2305c5a7bc61b7788ed"
  end

  resource "iniconfig" do
    url "https://files.pythonhosted.org/packages/01/e1/2069291243c926a2ff1cd706c7f3eeb9b62144bf60f77c9fb9ff2fb26bd3/iniconfig-2.3.1.tar.gz"
    sha256 "67f4b9c50da0dedf52af349e7749a80a9057a5031199791b906c3bb3ae878960"
  end

  resource "jinja2" do
    url "https://files.pythonhosted.org/packages/df/bf/f7da0350254c0ed7c72f3e33cef02e048281fec7ecec5f032d4aac52226b/jinja2-3.1.6.tar.gz"
    sha256 "0137fb05990d35f1275a587e9aee6d56da821fc83491a0fb838183be43f66d6d"
  end

  resource "jiter" do
    url "https://files.pythonhosted.org/packages/9a/20/8c1f26cf52b727ffa85be9d914f43ddc99c9480a92730590e558968ce637/jiter-0.21.0.tar.gz"
    sha256 "7c16b3907517644790b72a5c1616096caf355a018ef4431273b15493ce0b1eb8"
  end

  resource "markdown-it-py" do
    url "https://files.pythonhosted.org/packages/d6/42/7307c420a8571c10f5a10ecc9f5cccbb433093f4ba69e03f32efb09e05e6/markdown_it_py-4.4.0.tar.gz"
    sha256 "fd3818d620986c906b06e15cd8d2013a55fe58c948ce1fe6f2ebf926145a0503"
  end

  resource "markupsafe" do
    url "https://files.pythonhosted.org/packages/38/9b/e422a865e1d5d57d0e509b4e0bf1c1a70a7f6382c29a5aa428df994c8bc8/markupsafe-3.0.4.tar.gz"
    sha256 "2e9ad7dd851bf45fab9f75cbff4cb493fee9979e8d8c7c9c3ee119022518edd6"
  end

  resource "mdurl" do
    url "https://files.pythonhosted.org/packages/d6/54/cfe61301667036ec958cb99bd3efefba235e65cdeb9c84d24a8293ba1d90/mdurl-0.1.2.tar.gz"
    sha256 "bb413d29f5eea38f31dd4754dd7377d4465116fb207585f97bf925588687c1ba"
  end

  resource "multidict" do
    url "https://files.pythonhosted.org/packages/92/4d/3739e382b5af9b00f9a28e139931dcdb435e846627799766888ade5ffffa/multidict-7.3.0.tar.gz"
    sha256 "585b872616cf8b13fb406ade703174f8adc7787e947e2819ce7558cb6e56ae1c"
  end

  resource "nest-asyncio" do
    url "https://files.pythonhosted.org/packages/83/f8/51569ac65d696c8ecbee95938f89d4abf00f47d58d48f6fbabfe8f0baefe/nest_asyncio-1.6.0.tar.gz"
    sha256 "6f172d5449aca15afd6c646851f4e31e02c598d553a667e38cafa997cfec55fe"
  end

  resource "openai" do
    url "https://files.pythonhosted.org/packages/b5/6e/ef3676470109552dd10d01c767ac68cb1cdcf8cef4c0ec08509b9920d43c/openai-3.76.1.tar.gz"
    sha256 "04d08c01d7ed55cee7adb92476b4832f17f153e361acd8c7beb7f719cde89201"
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

  resource "opentelemetry-instrumentation-asgi" do
    url "https://files.pythonhosted.org/packages/bc/33/b6763f43a945879f13e3a83d123106b64cd2ebfcfa4dc8677220ba1a1cbc/opentelemetry_instrumentation_asgi-0.67b2.tar.gz"
    sha256 "a701d61fea54e4ff3c9a81c20aa57c8410f9e8074ff71aabb1ebb3b3c2ba405d"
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

  resource "opentelemetry-util-http" do
    url "https://files.pythonhosted.org/packages/34/1c/627fba82929458ec817ac0ff971da77d34b77105c35fd574c7f56f2452b9/opentelemetry_util_http-0.67b2.tar.gz"
    sha256 "eed670c937cdc3627435a3f7890cbeb8b2038ae2a6d5af63f070c3b741da09ca"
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

  resource "pkgconfig" do
    url "https://files.pythonhosted.org/packages/52/fd/0adde075cd3bfecd557bc7d757e00e231d34d8a6edb4c8d1642759254c21/pkgconfig-1.6.0.tar.gz"
    sha256 "4a5a6631ce937fafac457104a40d558785a658bbdca5c49b6295bc3fd651907f"
  end

  resource "pluggy" do
    url "https://files.pythonhosted.org/packages/bf/db/7fc19e6f2dc92a966727031389fc2e08b558f0f25eb7403c1119ad4713cd/pluggy-1.7.0.tar.gz"
    sha256 "d1eaa46ebb595891b860ab086b4d09c8588af65ebd4361b8e8f4bb8920b90ba8"
  end

  resource "poetry-core" do
    url "https://files.pythonhosted.org/packages/42/b5/50f1fda26c4fe5b1d6ce5cdf0391bdfa1ca12fdcb8ad68344d5cf678fc90/poetry_core-2.5.0.tar.gz"
    sha256 "81d04c9253b19d0604718268d781867c8f7b2128e5b25bbf1e84141eec6b89c4"
  end

  resource "portalocker" do
    url "https://files.pythonhosted.org/packages/22/0e/f2d4cbf18d54a7c0f9e677e2bbdbb9ce2412cd351c46d7fa2c44625a926f/portalocker-4.5.0.tar.gz"
    sha256 "80a98b111507da89685729816248e2d52e29fa78fd2523ae1b64b55817690fce"
  end

  resource "posthog" do
    url "https://files.pythonhosted.org/packages/2a/16/d168a88102920457224212813b34bf32bd397949d98ff9c2cf16ed515caa/posthog-7.91.4.tar.gz"
    sha256 "ec83a1b27cfd82d76ead4d38fda05baddfca81c42812c5bf373b9bd72ae66d2c"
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

  resource "pyfiglet" do
    url "https://files.pythonhosted.org/packages/c8/e3/0a86276ad2c383ce08d76110a8eec2fe22e7051c4b8ba3fa163a0b08c428/pyfiglet-1.0.4.tar.gz"
    sha256 "db9c9940ed1bf3048deff534ed52ff2dafbbc2cd7610b17bb5eca1df6d4278ef"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/79/ed/5d12f19e8ad5e6a2ba0e1e10cdb1de6ee77a266065dc893645412aeb82bc/pygments-2.21.1.tar.gz"
    sha256 "53c6f74de0141a082ac434e208b3f467b4698804b75b40e5e1570f331b04243d"
  end

  resource "pytest" do
    url "https://files.pythonhosted.org/packages/79/42/bb4641652e58dedeac2ec51abc1f8cae4fee4ec63899a0999016229a0f2a/pytest-9.2.0.tar.gz"
    sha256 "97c4f3b1f3c7414aa36465e09b8220f1d03627993bd51b1282e193753c80557b"
  end

  resource "pytest-asyncio" do
    url "https://files.pythonhosted.org/packages/2c/de/80724f9b5b9eca1a654179cae6edc51aaa0a355a9834a736e2a188b91780/pytest_asyncio-1.5.0.tar.gz"
    sha256 "92c8fa83ca419fd0d4bd6a34df6520dae435841d3733c319343249492adf37f7"
  end

  resource "pytest-repeat" do
    url "https://files.pythonhosted.org/packages/80/d4/69e9dbb9b8266df0b157c72be32083403c412990af15c7c15f7a3fd1b142/pytest_repeat-0.9.4.tar.gz"
    sha256 "d92ac14dfaa6ffcfe6917e5d16f0c9bc82380c135b03c2a5f412d2637f224485"
  end

  resource "pytest-rerunfailures" do
    url "https://files.pythonhosted.org/packages/d1/b0/6b5337f9d59b26b0069ea3d5e863c31dc04b69e51bbfb1cf2ea6328fba87/pytest_rerunfailures-16.7.tar.gz"
    sha256 "6956ddfb65ca1d07e7e3d99e2c5359d82300f4cb062e6049563bd2c106f72d5c"
  end

  resource "pytest-xdist" do
    url "https://files.pythonhosted.org/packages/c4/b3/4ffa3bf16345aa32a161d0cc68de837fb9a01824e37d855d6bedbe5ee57c/pytest_xdist-3.9.0.tar.gz"
    sha256 "be6fc4abb8221993f209b7b10ff02a00c98c42b14cf891b917bd56910ac2d1c8"
  end

  resource "python-dotenv" do
    url "https://files.pythonhosted.org/packages/82/6c/4ad2b1fd498588b670e69dede1e18e9e12674789105b7bf0e373abbd06f2/python_dotenv-1.2.5.tar.gz"
    sha256 "1167a9181eac99aaee333b23145ef2c9c4f616bb079738aa7f4ccd2bbcaac245"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
    sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
  end

  resource "questionary" do
    url "https://files.pythonhosted.org/packages/f6/45/eafb0bba0f9988f6a2520f9ca2df2c82ddfa8d67c95d6625452e97b204a5/questionary-2.1.1.tar.gz"
    sha256 "3d7e980292bb0107abaa79c68dd3eee3c561b83a0f89ae482860b181c8bd412d"
  end

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"
  end

  resource "rich" do
    url "https://files.pythonhosted.org/packages/e9/67/cae617f1351490c25a4b8ac3b8b63a4dda609295d8222bad12242dfdc629/rich-14.3.4.tar.gz"
    sha256 "817e02727f2b25b40ef56f5aa2217f400c8489f79ca8f46ea2b70dd5e14558a9"
  end

  resource "sentry-sdk" do
    url "https://files.pythonhosted.org/packages/0c/35/9e197be685a532adcb86a4cf7f791b2a590e072b9b65389429e5fdec9c47/sentry_sdk-3.1.0.tar.gz"
    sha256 "f1c58b825e0399a75b79b624011ad68df74569c4da6b7095d938d5b04639668b"
  end

  resource "setuptools" do
    url "https://files.pythonhosted.org/packages/70/b3/c19426f783614d625699a4b247faf628ea9ab1db228674491767b417f9e1/setuptools-84.2.1.tar.gz"
    sha256 "3ff8b3b5492a0aa66960f4419365a86b84e013070d4313e4d4a6894f5d64d6bc"
  end

  resource "setuptools-scm" do
    url "https://files.pythonhosted.org/packages/85/d8/fc143f88819ccf10ba2388ba86732ee2de193e578234e25a783f6cc14bf7/setuptools_scm-10.3.4.tar.gz"
    sha256 "a69f28bfc245608781205e912faae437c2b2165773afa4e7b979d77447a69dd2"
  end

  resource "shellingham" do
    url "https://files.pythonhosted.org/packages/58/15/8b3609fd3830ef7b27b655beb4b4e9c62313a4e8da8c676e142cc210d58e/shellingham-1.5.4.tar.gz"
    sha256 "8dbca0739d487e5bd35ab3ca4b36e11c4078f3a234bfce294b0a0291363404de"
  end

  resource "sniffio" do
    url "https://files.pythonhosted.org/packages/a2/87/a6771e1546d97e7e041b6ae58d80074f81b7d5121207425c964ddf5cfdbd/sniffio-1.3.1.tar.gz"
    sha256 "f4324edc670a0f49750a81b895f35c3adb843cca46f0530f79fc1babb23789dc"
  end

  resource "tabulate" do
    url "https://files.pythonhosted.org/packages/ec/fe/802052aecb21e3797b8f7902564ab6ea0d60ff8ca23952079064155d1ae1/tabulate-0.9.0.tar.gz"
    sha256 "0095b12bf5966de529c0feb1fa08671671b3368eec77d7ef7ab114be2c068b3c"
  end

  resource "tenacity" do
    url "https://files.pythonhosted.org/packages/82/9e/497c1c8ebe5a5b5d1d4a7511aea22c0bb1a97e3170d98abdef0e1b34265a/tenacity-9.2.1.tar.gz"
    sha256 "a606b5c808d0cded4a359d5b9932d867ff2a6a6b64d37350260fd01bbdf83839"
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

  resource "typer" do
    url "https://files.pythonhosted.org/packages/a8/84/3551659d0d3d54c329b8ac35754c17e4e1270f59910c2c1e5a13f7366d29/typer-0.29.5.tar.gz"
    sha256 "10a9806f2b03a5579ab2ebce39c5daba9c268b61b1a3e485db040ea0e1342e68"
  end

  resource "typing-extensions" do
    url "https://files.pythonhosted.org/packages/f6/cc/6253133b5bb138fc3306cebfbda2c520f545d36b5be2c7255cc528bb45d6/typing_extensions-4.16.0.tar.gz"
    sha256 "dc983d19a509c94dba722ee6abd33940f7c05a89e243c47e907eb4db6f1a43e5"
  end

  resource "typing-inspection" do
    url "https://files.pythonhosted.org/packages/ff/50/0195198eb1d75bab716bb0a813abea4cc394bfa17a92a189f021a34859af/typing_inspection-0.4.5.tar.gz"
    sha256 "7f16c411e7930dc79596d42ab44672a3fe5f60eb34b781a1647e7872363120c7"
  end

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/d4/a4/bbf89623456fed491a6620fb1983795ae40d3bdd29baa3816895f4047240/urllib3-2.8.1.tar.gz"
    sha256 "e7d3300530d62cdca7358781619e2d9ec169098e948ec0a2c5bef45b652f6b95"
  end

  resource "uv-dynamic-versioning" do
    url "https://files.pythonhosted.org/packages/6f/c8/fa500ee29af69cfeeea5ff6d6597919f1989b2e3f1a236c3006bdb21d320/uv_dynamic_versioning-0.14.1.tar.gz"
    sha256 "8642db686ce5c50417035e7a257ac73b7e5c3a7a32c33e45bd7e36ba22eeb648"
  end

  resource "vcs-versioning" do
    url "https://files.pythonhosted.org/packages/ad/e7/2a691db7d076b75d099fdba1a14cd966931f2aeb591e77f6d22f15097326/vcs_versioning-2.6.0.tar.gz"
    sha256 "22e9159288e2d8bca2fa6f6c31c34c9c66aec157f60e9e526f5d160d2516d60f"
  end

  resource "wcwidth" do
    url "https://files.pythonhosted.org/packages/26/a7/47de4acf6d05145685a9c8ac9de666af935a1cf491197e8add76d4c4f21d/wcwidth-0.9.6.tar.gz"
    sha256 "17ed780897b9dcc95eb71324425b2bc0500a6f4d4f2461db6ac4fd212daa3f3c"
  end

  resource "wheel" do
    url "https://files.pythonhosted.org/packages/d0/20/50ed6bdf27dec98b568a8ae25dc599f35baa3d9709f9e83fd1edb56b9a90/wheel-0.48.0.tar.gz"
    sha256 "94800765601e9171bf5d58d066e640662842bcedcbab982b2c90787a2c987322"
  end

  resource "wrapt" do
    url "https://files.pythonhosted.org/packages/9c/b0/f752d19e1e83ab8bd64aeccfde32ff086aee3ef08520f7340b69a8d0a4d2/wrapt-2.5.2.tar.gz"
    sha256 "551cb49e88b3722faad780303833bc4fa70685fb1773270fb98b40d39d9fddbf"
  end

  resource "yarl" do
    url "https://files.pythonhosted.org/packages/75/16/e8be8e2fb175bbf41a0680381a319f1199fae256588241a2ac8677eafb49/yarl-1.25.1.tar.gz"
    sha256 "03dd38de09bc213e9a8b29761eec33ee1d5318dac0e49d8af36e4d27830e23a7"
  end

  deny_network_access!

  def fetch
    ENV.prepend_path "PATH", formula_opt_bin("rust")
    %w[jiter pydantic-core].each do |name|
      resource(name).stage { system "cargo", "fetch", "--locked" }
    end
  end

  def install
    ENV.prepend_path "PATH", formula_opt_bin("rust")
    ENV["CARGO_NET_OFFLINE"] = "true"
    ENV["GRPC_PYTHON_BUILD_EXT_COMPILER_JOBS"] = ENV.make_jobs.to_s
    ENV.delete "PYTHONPATH"
    # Keep pip's driver outside the isolated target, even after its bin directory is on PATH.
    build_python = formula_opt_bin("python@3.13")/"python3.13"
    venv = virtualenv_create(libexec, build_python, system_site_packages: false)
    ENV.prepend_path "PATH", libexec/"bin"
    build_resources = %w[
      flit-core packaging setuptools wheel cython calver poetry-core pathspec tomlkit trove-classifiers
      vcs-versioning setuptools-scm pluggy hatchling hatch-vcs hatch-fancy-pypi-readme expandvars pdm-backend
      pkgconfig markupsafe jinja2 dunamai uv-dynamic-versioning
    ]
    # Maturin's pure Python SDK is a build input, never part of the target runtime.
    with_env(PYTHONPATH: formula_opt_prefix("maturin")/Language::Python.site_packages("python3.13")) do
      build_resources.each do |name|
        venv.pip_install resource(name), build_isolation: false
      end
      # portalocker asks for uv_build.
      resource("portalocker").stage do
        inreplace "pyproject.toml" do |s|
          s.gsub!(/uv_build[<>=][^"]*/, "hatchling")
          s.gsub! "uv_build", "hatchling.build"
        end
        venv.pip_install Pathname.pwd, build_isolation: false
      end
      installed_resources = build_resources + %w[portalocker]
      venv.pip_install resources.reject { |r| installed_resources.include?(r.name) }, build_isolation: false
      venv.pip_install_and_link buildpath, build_isolation: false
    end
    system build_python, "-m", "pip", "--python=#{venv.root}/bin/python", "check"
  end

  test do
    # The version entrypoint imports DeepEval; use its supported opt-outs before any import.
    ENV["DEEPTEAM_TELEMETRY_OPT_OUT"] = "YES"
    ENV["DEEPEVAL_TELEMETRY_OPT_OUT"] = "1"
    ENV["DEEPEVAL_DISABLE_DOTENV"] = "1"
    ENV["DEEPEVAL_UPDATE_WARNING_OPT_IN"] = "0"
    ENV["DEEPEVAL_FILE_SYSTEM"] = "READ_ONLY"
    ENV["DEEPEVAL_HOME"] = testpath/".deepeval"
    ENV["XDG_CONFIG_HOME"] = testpath/"config"
    ENV["XDG_CACHE_HOME"] = testpath/"cache"
    ENV["PYTHONNOUSERSITE"] = "1"
    ENV.delete "PYTHONPATH"
    ENV.delete "ERROR_REPORTING"
    ENV["PYTHONWARNINGS"] = "ignore::SyntaxWarning"
    assert_match version.to_s, shell_output("#{bin}/deepteam --version")

    (testpath/"config.yaml").write <<~YAML
      min_severity: high
      include:
        - owned.py
      diffs_only: true
    YAML
    expected_versions = resources.to_h { |r| [r.name, r.version.to_s] }
    pydantic_core_version = resource("pydantic-core").version.to_s
    (testpath/"consumer.py").write <<~PYTHON
      import importlib.machinery
      import importlib.metadata
      import json
      from pathlib import Path
      from packaging.version import Version
      import jiter
      import pydantic_core
      import yaml
      from pydantic import ValidationError
      from pydantic_core import SchemaValidator, core_schema
      from deepteam.code_scanner.config import load_config
      from deepteam.code_scanner.schema import CodeChunk

      expected = json.loads(#{expected_versions.to_json.inspect})
      for name, version in expected.items():
          assert Version(importlib.metadata.version(name)) == Version(version), name
      assert isinstance(pydantic_core._pydantic_core.__loader__, importlib.machinery.ExtensionFileLoader)
      assert pydantic_core.__version__ == #{pydantic_core_version.inspect}
      validator = SchemaValidator(core_schema.int_schema(gt=0))
      assert validator.validate_json(b"7") == 7
      try:
          validator.validate_json(b"-1")
      except ValidationError as error:
          assert error.errors()[0]["type"] == "greater_than"
      else:
          raise AssertionError("native validator accepted a negative integer")

      assert yaml.__with_libyaml__
      config = load_config(path="config.yaml")
      assert config.min_severity == "high" and config.include == ["owned.py"] and config.diffs_only
      chunk = CodeChunk.model_validate_json('{"file_path":"owned.py","content":"value = 7","start_line":3}')
      assert chunk.start_line == 3 and chunk.model_dump()["content"] == "value = 7"
      try:
          CodeChunk.model_validate_json('{"file_path":"owned.py","content":"value = 7","start_line":"invalid"}')
      except ValidationError as error:
          assert error.errors()[0]["loc"] == ("start_line",)
      else:
          raise AssertionError("app schema accepted an invalid line number")
      assert jiter.from_json(b'{"owned":[1,2]}') == {"owned": [1, 2]}
      try:
          jiter.from_json(b'{"owned":')
      except ValueError:
          pass
      else:
          raise AssertionError("native JSON parser accepted incomplete JSON")
      assert not Path(".deepteam/telemetry.txt").exists()
      print("native validation and owned configuration passed")
    PYTHON
    assert_match "native validation and owned configuration passed",
                 shell_output("#{libexec}/bin/python -I #{testpath}/consumer.py")
    system formula_opt_bin("python@3.13")/"python3.13", "-m", "pip",
           "--python=#{libexec}/bin/python", "check"
  end
end
