class Darnit < Formula
  include Language::Python::Virtualenv

  desc "Pluggable security and compliance auditing framework with MCP support"
  homepage "https://github.com/darnitdevorg/darnit"
  url "https://files.pythonhosted.org/packages/a5/48/766133cac670c6048d1e12ae9c6eff07ef0dd91a341277496a213f7ead4a/darnit_mcp-0.1.1.tar.gz"
  sha256 "82ab48d08cde8030fe09799dccacd57a7130eb0f8e255ef5c0ee32a69c3b6586"
  license "Apache-2.0"
  head "https://github.com/darnitdevorg/darnit.git", branch: "main"

  depends_on "cython" => :build
  depends_on "maturin" => :build
  depends_on "pybind11" => :build
  depends_on "rust" => :build
  depends_on "abseil"
  depends_on "certifi" => :no_linkage
  depends_on "cryptography" => :no_linkage
  depends_on "libyaml"
  depends_on "pydantic" => :no_linkage
  depends_on "python@3.15"
  depends_on "re2"
  depends_on "rpds-py" => :no_linkage

  pypi_packages package_name:     "darnit-mcp",
                exclude_packages: %w[certifi cryptography pydantic rpds-py tree-sitter-language-pack],
                extra_packages:   %w[
                  calver dunamai flit-core hatch-fancy-pypi-readme hatch-vcs hatchling pathspec pdm-backend
                  pluggy poetry-core setuptools setuptools-scm tomlkit tree-sitter trove-classifiers
                  uv-dynamic-versioning vcs-versioning wheel
                ]

  resource "anthropic" do
    url "https://files.pythonhosted.org/packages/30/30/719b9a853c690db065999043646ad7e26bd45d5639ea2f17bb2c70393c54/anthropic-2.20.0.tar.gz"
    sha256 "ccea8215a31c3bf5d81eb583c68a4017e1508cb605d2462f65a5cc41ea2d0281"
  end

  resource "anyio" do
    url "https://files.pythonhosted.org/packages/a1/98/7e457a3b014976887a050561955c0b76e1e7e2d6e27b78ecef2ef80518f2/anyio-4.16.0.tar.gz"
    sha256 "59bb03251907983d1603d27c3087ddb1e93299ea2163adcdba37899a4fb12ffb"
  end

  resource "attrs" do
    url "https://files.pythonhosted.org/packages/9a/8e/82a0fe20a541c03148528be8cac2408564a6c9a0cc7e9171802bc1d26985/attrs-26.1.0.tar.gz"
    sha256 "d03ceb89cb322a8fd706d4fb91940737b6642aa36998fe130a9bc96c985eff32"
  end

  resource "calver" do
    url "https://files.pythonhosted.org/packages/4a/96/0c57e3e228ffc54074867406b659b197678674f1f0bf600d114965289834/calver-2025.10.20.tar.gz"
    sha256 "c98b376c2424642224d456b2f70c51402343e008c63d204634665e1a2a2835f5"
  end

  resource "cel-python" do
    url "https://files.pythonhosted.org/packages/61/4e/f821948a5bbd7a98a218720f831a62216f79a98e43b13d9ab2f98e37c5f8/cel_python-0.5.0.tar.gz"
    sha256 "3eb0a619e8df0f338d0430cda01427a742e77e3c433a1c7c3ebd409cd804c45a"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "darnit-baseline" do
    url "https://files.pythonhosted.org/packages/4e/3c/d0659acb94f8dfcae368a7ab597585338faaf6802899fc602a179ec01c05/darnit_baseline-0.1.1.tar.gz"
    sha256 "423c7e3fe68a2c5ea7c59f7e6a1fcd46938beeb3566b71d19c48e9f6c5e90193"
  end

  resource "darnit-core" do
    url "https://files.pythonhosted.org/packages/9e/6b/a7ec97e6417571ed946f11b5bf6a62ff063d6335f0f53e12f8b424a047ca/darnit_core-0.1.1.tar.gz"
    sha256 "9ef81d65b388ba1e85db8f2632b239dd719db74a48cb7b0ed0d0bd1a0fbafbd7"
  end

  resource "darnit-gittuf" do
    url "https://files.pythonhosted.org/packages/cf/fa/754ae98ff315ef09dc04101e0aa3a00e741fabb51644bdc389bb6103d0ae/darnit_gittuf-0.1.1.tar.gz"
    sha256 "d8a6f319aa6266798fc9e12679f3ad5b78b1005e60bc3e953a9960ee454cbce7"
  end

  resource "darnit-reproducibility" do
    url "https://files.pythonhosted.org/packages/71/09/16bba141893f95f0ff6b0381b181fb17cfa45c78b7f3bfe322817f400eee/darnit_reproducibility-0.1.1.tar.gz"
    sha256 "69b9c2e17cc0cf196c9aae03f9a317847254922fa8a646dd0db60358a323cba6"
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

  resource "flit-core" do
    url "https://files.pythonhosted.org/packages/d3/8b/0370578a456986d6995344967a479dd5c9d4e064681550c2a9594bb58b4a/flit_core-4.2.0.tar.gz"
    sha256 "84e4e4d8fdd45ba2613800a3ebc6834de26d47ec9746efc3719f94181137b460"
  end

  resource "genai-prices" do
    url "https://files.pythonhosted.org/packages/7f/ff/cb9d1191d6e24e854cc61e752f53f30613895c6d5a312712808694331fce/genai_prices-0.3.0.tar.gz"
    sha256 "3ddd90d9bbccc0afd190eccc95056a872005d3b3544ecd2f4f278ee0859867f6"
  end

  resource "google-re2" do
    url "https://files.pythonhosted.org/packages/60/17/6f4b92aa26860a5e9594addcd3511e9f58edde60a6c541c8064c8bbd420f/google_re2-1.1.20261208.tar.gz"
    sha256 "5698d1fd7936d13267d16234db874856c8b8ee85764b9537cfc7d4c09ef82951"
  end

  resource "griffelib" do
    url "https://files.pythonhosted.org/packages/36/e2/0f5d8ed08766bc6dcd3eebf5a6623d83cbca33a6e4c90aef57156ce745ad/griffelib-2.4.1.tar.gz"
    sha256 "40c028dd2e623f464423f0e11e3c553158f1cf4f1368239a370534d73e1407ff"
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
    url "https://files.pythonhosted.org/packages/5b/0a/1876043c01e3b70e99f7191e7ee27d7814ce78c53bbd45192fe49b4b1f1d/httpcore2-2.18.1.tar.gz"
    sha256 "102fedc5041ea203b7776445c5a3a41566d8225b030a4bb33cd9c7486645cd5e"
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
    url "https://files.pythonhosted.org/packages/07/34/15ac43ec1628a2528169ae86189ebdfa59bf7987e75fe3060a858f3c0902/httpx2-2.18.1.tar.gz"
    sha256 "f88c9d269efd0b6ee4a8e646a58d2729e91deca8573c99b735de5c9623cb58d6"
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
    url "https://files.pythonhosted.org/packages/67/de/8dfd06a2153d8ab6a83a8ca8f8ae3ff860ce2fe324ee6a5d05294b621c2a/jiter-0.19.0.tar.gz"
    sha256 "ba3064f8be276d7cfb83c2fb85c858be533da2c2f80f9b048c3781b45a57a195"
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

  resource "lark" do
    url "https://files.pythonhosted.org/packages/da/34/28fff3ab31ccff1fd4f6c7c7b0ceb2b6968d8ea4950663eadcb5720591a0/lark-1.3.1.tar.gz"
    sha256 "b426a7a6d6d53189d318f2b6236ab5d6429eaf09259f1ca33eb716eed10d2905"
  end

  resource "logfire-api" do
    url "https://files.pythonhosted.org/packages/a5/96/f88ca441df428d281080c4840afe4817c443c3bb59486b79daa3c1e8575d/logfire_api-6.2.0.tar.gz"
    sha256 "f4583a9c818fc4638a53d43c2de8f8850eeac897272db674548db14775db97ea"
  end

  resource "markupsafe" do
    url "https://files.pythonhosted.org/packages/38/9b/e422a865e1d5d57d0e509b4e0bf1c1a70a7f6382c29a5aa428df994c8bc8/markupsafe-3.0.4.tar.gz"
    sha256 "2e9ad7dd851bf45fab9f75cbff4cb493fee9979e8d8c7c9c3ee119022518edd6"
  end

  resource "mcp" do
    url "https://files.pythonhosted.org/packages/ba/93/0142dc84a666daf8ad51a34268f34c12fd6fda4f3810c4be2504eecc8212/mcp-1.30.0.tar.gz"
    sha256 "445414625fce5c295faa505bb11bacece661ab6f4028d57c935db57820b7a3e4"
  end

  resource "opentelemetry-api" do
    url "https://files.pythonhosted.org/packages/7d/b0/99de1d44362c8cafb4ea383f28274fd5af2c06ca538983c912e1f9a6ec67/opentelemetry_api-1.46.1.tar.gz"
    sha256 "070965952c8c5c5fe4784b19c1a413aaa9d4f9e0651bc3cbac4aa8a74888acd9"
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

  resource "pendulum" do
    url "https://files.pythonhosted.org/packages/d8/3f/345b5bc712ce806f3b5fbce6eea141f46713b2c1a7654eaead1b2593d5a1/pendulum-3.3.0.tar.gz"
    sha256 "9aceb5b24e9f55381df08187397e88546b5ba82f698b741cbf1a05c5e2369116"
  end

  resource "pluggy" do
    url "https://files.pythonhosted.org/packages/bf/db/7fc19e6f2dc92a966727031389fc2e08b558f0f25eb7403c1119ad4713cd/pluggy-1.7.0.tar.gz"
    sha256 "d1eaa46ebb595891b860ab086b4d09c8588af65ebd4361b8e8f4bb8920b90ba8"
  end

  resource "poetry-core" do
    url "https://files.pythonhosted.org/packages/42/b5/50f1fda26c4fe5b1d6ce5cdf0391bdfa1ca12fdcb8ad68344d5cf678fc90/poetry_core-2.5.0.tar.gz"
    sha256 "81d04c9253b19d0604718268d781867c8f7b2128e5b25bbf1e84141eec6b89c4"
  end

  resource "pydantic-ai-slim" do
    url "https://files.pythonhosted.org/packages/9f/0c/472178103125ced0e16ebbd89a4e384a1dfb6c77579027eae2048080db32/pydantic_ai_slim-2.80.0.tar.gz"
    sha256 "5f4978cc2d5ff31fa79ae0233067ae6d292b33eab39881ded5d028e6bde7de32"
  end

  resource "pydantic-graph" do
    url "https://files.pythonhosted.org/packages/a8/d9/ef25770d8b4b5511ade892e5509d974b823059b83910c61b93915b03f9ad/pydantic_graph-2.80.0.tar.gz"
    sha256 "61e450faf5f2239ca0bcd2b37a54a4f66d6e0502b36241e955ac2793c3d37333"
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
    url "https://files.pythonhosted.org/packages/74/26/2fbeedb218a787a5eea551c7532cac4e009f83d689dd2faa0d0353473f86/python_dotenv-1.2.4.tar.gz"
    sha256 "f0d53e69935a851c0dcc78f3ab7aaccd8cabef0b92382b576b824212902873c0"
  end

  resource "python-multipart" do
    url "https://files.pythonhosted.org/packages/7e/c0/c753d487a83d873f6946cee6cbc26cea3fe59a476ad0de99a14938a2fbd8/python_multipart-0.0.34.tar.gz"
    sha256 "b998ae90ca6e1e363261ce2e0e230281b8af53867b757970abd69ee9edcd843a"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/76/b8/c0b780928e2fb1c87e9e375818c6f121da2398b071012d1747be300b83f4/pyyaml-6.0.4.tar.gz"
    sha256 "e24bf71af8a432d7808fabff134d38dfe16d3cbb41f2873bb4b1e42422de0a1a"
  end

  resource "referencing" do
    url "https://files.pythonhosted.org/packages/22/f5/df4e9027acead3ecc63e50fe1e36aca1523e1719559c499951bb4b53188f/referencing-0.37.0.tar.gz"
    sha256 "44aefc3142c5b842538163acb373e24cce6632bd54bdb01b21ad5863489f50d8"
  end

  resource "ruamel-yaml" do
    url "https://files.pythonhosted.org/packages/c7/3b/ebda527b56beb90cb7652cb1c7e4f91f48649fbcd8d2eb2fb6e77cd3329b/ruamel_yaml-0.19.1.tar.gz"
    sha256 "53eb66cd27849eff968ebf8f0bf61f46cdac2da1d1f3576dd4ccee9b25c31993"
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
    url "https://files.pythonhosted.org/packages/12/c0/eb8c9eec5c0e29ce2a1c4d4654ddfb06c77b52b4db63ab40226198456be6/sse_starlette-3.7.1.tar.gz"
    sha256 "9a8256e3e80a0fdc8d1dec14f2bb0b3f304c99f23a6d4d26c61ff50145761597"
  end

  resource "starlette" do
    url "https://files.pythonhosted.org/packages/48/bb/3d8757f21e9a53d9035c9eb039a777047139a16bfdbedfc7a58241c3d914/starlette-1.10.0.tar.gz"
    sha256 "b8399098d4c1e3522734f7235dc79b1fc967f96cf139c81e0fa30479e0685f9b"
  end

  resource "tomlkit" do
    url "https://files.pythonhosted.org/packages/c9/85/4a7c68111c057a6498f5bc721ef93b388b420bb31d7020759f18a5f0c2ec/tomlkit-0.15.3.tar.gz"
    sha256 "b3c3020ec1a4bd469d12e31fb4da938e7f6ba758cdbec3fd9047db63120eaf81"
  end

  resource "tree-sitter" do
    url "https://files.pythonhosted.org/packages/6f/ed/07c594be37b6fd8d4b43b1deb7acc03008a613bf0fa6e3e8576ebb5639fe/tree_sitter-0.27.0.tar.gz"
    sha256 "5ac47f29033af9c01b034f79f0234cde40d73a36976bce05256b3dbf05a2db4b"
  end

  resource "tree-sitter-language-pack" do
    url "https://github.com/kreuzberg-dev/tree-sitter-language-pack/archive/refs/tags/v1.6.2.tar.gz"
    sha256 "e178aaa6d857033aa19e8b4209d1dbfa577196a86faf64e4ebc32ae58dcb732a"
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

  resource "uv-dynamic-versioning" do
    url "https://files.pythonhosted.org/packages/6f/c8/fa500ee29af69cfeeea5ff6d6597919f1989b2e3f1a236c3006bdb21d320/uv_dynamic_versioning-0.14.1.tar.gz"
    sha256 "8642db686ce5c50417035e7a257ac73b7e5c3a7a32c33e45bd7e36ba22eeb648"
  end

  resource "uvicorn" do
    url "https://files.pythonhosted.org/packages/b5/ed/e5edf642fd8ce51f4695d71ce6ac8a3396bf04ddc0c58fa1e88979096117/uvicorn-0.56.0.tar.gz"
    sha256 "060a22a20146effda0dc29a84b500504a5645f357b796f2e53c075b39c3ca440"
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
    # Maturin reads Cargo metadata for every target, not just the build host.
    resource("jiter").stage { system "cargo", "fetch", "--locked" }
    resource("pendulum").stage { cd("rust") { system "cargo", "fetch", "--locked" } }
    resource("tree-sitter-language-pack").stage { system "cargo", "fetch", "--locked" }
  end

  def install
    ENV["CARGO_NET_OFFLINE"] = "true"
    ENV["PYYAML_FORCE_LIBYAML"] = "1"
    ENV["PYO3_USE_ABI3_FORWARD_COMPATIBILITY"] = "1"
    ENV.delete("GITHUB_ACTIONS")

    ENV.append_path "PYTHONPATH", formula_opt_libexec("cython")/Language::Python.site_packages("python3.15")
    %w[maturin pybind11].each do |sdk|
      ENV.append_path "PYTHONPATH", formula_opt_prefix(sdk)/Language::Python.site_packages("python3.15")
    end

    build_resources = %w[
      flit-core
      packaging
      pathspec
      pdm-backend
      poetry-core
      setuptools
      calver
      dunamai
      markupsafe
      jinja2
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
    ]

    venv = virtualenv_create(libexec, "python3.15")
    build_resources.each do |name|
      venv.pip_install resource(name), build_isolation: false
    end

    resource("dnspython").stage do
      inreplace "pyproject.toml" do |s|
        s.gsub! 'requires = ["uv_build>=0.9.21,<0.14.0"]', 'requires = ["hatchling"]'
        s.gsub! 'build-backend = "uv_build"', 'build-backend = "hatchling.build"'
      end
      (Pathname.pwd/"pyproject.toml").append_lines <<~TOML

        [tool.hatch.build.targets.wheel]
        packages = ["dns"]
      TOML
      venv.pip_install Pathname.pwd, build_isolation: false
    end

    resource("tree-sitter-language-pack").stage do
      cd "crates/ts-pack-python" do
        venv.pip_install Pathname.pwd, build_isolation: false
      end
    end

    special_resources = build_resources + %w[dnspython darnit-core tree-sitter-language-pack]
    if build.head?
      workspace_resources = %w[darnit-baseline darnit-gittuf darnit-reproducibility]
      venv.pip_install resources.reject { |r| (special_resources + workspace_resources).include?(r.name) },
                       build_isolation: false
      venv.pip_install_and_link buildpath/"packages/darnit", build_isolation: false
      workspace_resources.each do |pkg|
        venv.pip_install buildpath/"packages/#{pkg}", build_isolation: false
      end
    else
      venv.pip_install resources.reject { |r| special_resources.include?(r.name) }, build_isolation: false
      venv.pip_install_and_link resource("darnit-core"), build_isolation: false
    end
    venv.pip_install buildpath, build_isolation: false
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/darnit --version")

    frameworks = shell_output("#{bin}/darnit list 2>&1")
    assert_match "openssf-baseline", frameworks
    assert_match "gittuf", frameworks
    assert_match "reproducibility", frameworks
  end
end
