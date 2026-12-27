class Krr < Formula
  include Language::Python::Virtualenv

  desc "Prometheus-based Kubernetes Resource Recommendations"
  homepage "https://github.com/robusta-dev/krr"
  url "https://github.com/robusta-dev/krr/archive/refs/tags/v1.31.3.tar.gz"
  sha256 "c99906bc270bd1ab864c74f41d09b6ec6254413b8c359bc02e3d4b4612da14a5"
  license "MIT"
  revision 1
  head "https://github.com/robusta-dev/krr.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ead5748f3c3615e707337a5fd4c3ef0da489984fab08506c532b5b1b3daa95a8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b00c7ce16f36595554c19446826d50bd0342034f5830e232b080b7d2a63c27a2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f43782b4b1cd51a7c6e72fd4f7faeee5eadc42d3894cc1f31ea060b3976dd0d0"
    sha256 cellar: :any,                 arm64_linux:   "2689948427f6ca15947b67233ea5e75c369872de141ea96fcf0c600047465a15"
    sha256 cellar: :any,                 x86_64_linux:  "de896ba06d5bd375ef222d882d1957f984b10e3e5814e4dec572ebf7be945e08"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "libyaml"
  depends_on "python@3.12"

  on_linux do
    depends_on "autoconf" => :build # for patchelf
    depends_on "automake" => :build # for patchelf
    depends_on "libtool" => :build # for patchelf
    depends_on "patchelf" => :build
    depends_on "openblas"
  end

  # krr is not on PyPI and its Python bound (<=3.12.9) makes pip reject the release archive, so list its requirements.
  # `==` entries follow upstream's own upper bounds, with these exceptions:
  # - cachetools is imported by krr but not declared
  # - click 8.1 and python-dateutil 2 are the last series that typer 0.7 and pandas 2.2 work with
  # - google-auth 2.47 is the last release that does not require cryptography
  pypi_packages package_name:   "",
                extra_packages: %w[
                  alive-progress cachetools certifi click==8.1.8 google-auth==2.47.0 idna==3.15 kubernetes==26.1.0
                  numpy==1.26.4 pandas==2.2.2 prometheus-api-client prometrix==0.2.12 pyasn1 pydantic==1.10.27
                  python-dateutil==2.9.0.post0 python-json-logger==3.3.0 pyyaml==6.0.1 requests setuptools==83.0.0
                  slack-sdk tenacity typer[all]==0.7.0 typing-extensions urllib3 zipp==3.23.1
                ]

  resource "about-time" do
    url "https://files.pythonhosted.org/packages/1c/3f/ccb16bdc53ebb81c1bf837c1ee4b5b0b69584fd2e4a802a2a79936691c0a/about-time-4.2.1.tar.gz"
    sha256 "6a538862d33ce67d997429d14998310e1dbfda6cb7d9bbfbf799c4709847fece"
  end

  resource "alive-progress" do
    url "https://files.pythonhosted.org/packages/9a/26/d43128764a6f8fe1668c4f87aba6b1fe52bea81d05a35c84a70d3c70b6f7/alive-progress-3.3.0.tar.gz"
    sha256 "457dd2428b48dacd49854022a46448d236a48f1b7277874071c39395307e830c"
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

  resource "certifi" do
    url "https://files.pythonhosted.org/packages/51/33/4cd27639502f010084bcef7a2036391dd637439901341ce1a530f36f6e51/certifi-2026.11.20.tar.gz"
    sha256 "af1cb240a8133f105aa52684a3a3258339d7f2fd0bd4e2812698ff5cf5588c4e"
  end

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/b9/2e/0090cbf739cee7d23781ad4b89a9894a41538e4fcf4c31dcdd705b78eb8b/click-8.1.8.tar.gz"
    sha256 "ed53c9d8990d83c2a27deae68e4ee337473f6330c040a31d4225c9574d16096a"
  end

  resource "colorama" do
    url "https://files.pythonhosted.org/packages/d8/53/6f443c9a4a8358a93a6792e2acffb9d9d5cb0a5cfd8802644b7b1c9a02e4/colorama-0.4.6.tar.gz"
    sha256 "08695f5cb7ed6e0531a20572697297273c47b8cae5a63ffc6d6ed5c201be6e44"
  end

  resource "commonmark" do
    url "https://files.pythonhosted.org/packages/3e/e4/0800832e530c88a8f80cb9e486879ea74257062dfe03a38c1ad535c2860e/commonmark-0.9.2.tar.gz"
    sha256 "194d693e0c1ac49e83c26455bdeeb2483235e6280313c58b11d0b71c19f58ed1"
  end

  resource "dateparser" do
    url "https://files.pythonhosted.org/packages/89/d9/d15e289b14dd41758bcc89ad41cab96647ed221e7d4fa8b0dc27bf089740/dateparser-1.5.1.tar.gz"
    sha256 "1c3d4a568b4f4d615adfc2945b54596adffc14f955c9b435030b5236226a4366"
  end

  resource "google-auth" do
    url "https://files.pythonhosted.org/packages/60/3c/ec64b9a275ca22fa1cd3b6e77fefcf837b0732c890aa32d2bd21313d9b33/google_auth-2.47.0.tar.gz"
    sha256 "833229070a9dfee1a353ae9877dcd2dec069a8281a4e72e72f77d4a70ff945da"
  end

  resource "graphemeu" do
    url "https://files.pythonhosted.org/packages/76/20/d012f71e7d00e0d5bb25176b9a96c5313d0e30cf947153bfdfa78089f4bb/graphemeu-0.7.2.tar.gz"
    sha256 "42bbe373d7c146160f286cd5f76b1a8ad29172d7333ce10705c5cc282462a4f8"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/82/77/7b3966d0b9d1d31a36ddf1746926a11dface89a83409bf1483f0237aa758/idna-3.15.tar.gz"
    sha256 "ca962446ea538f7092a95e057da437618e886f4d349216d2b1e294abfdb65fdc"
  end

  resource "jmespath" do
    url "https://files.pythonhosted.org/packages/d3/59/322338183ecda247fb5d1763a6cbe46eff7222eaeebafd9fa65d4bf5cb11/jmespath-1.1.0.tar.gz"
    sha256 "472c87d80f36026ae83c6ddd0f1d05d4e510134ed462851fd5f754c8c3cbb88d"
  end

  resource "kubernetes" do
    url "https://files.pythonhosted.org/packages/34/19/2f351c0eaf05234dc33a6e0ffc7894e9dedab0ff341311c5b4ba44f2d8ac/kubernetes-26.1.0.tar.gz"
    sha256 "5854b0c508e8d217ca205591384ab58389abdae608576f9c9afc35a3c76a366c"
  end

  resource "numpy" do
    url "https://files.pythonhosted.org/packages/65/6e/09db70a523a96d25e115e71cc56a6f9031e7b8cd166c1ac8438307c14058/numpy-1.26.4.tar.gz"
    sha256 "2a02aba9ed12e4ac4eb3ea9421c420301a0c6460d9830d74a9df87efa4912010"
  end

  resource "oauthlib" do
    url "https://files.pythonhosted.org/packages/33/17/2bb072de0b990303c985f26869fd47bb179024a051f47e7f9d208eb92f8e/oauthlib-4.0.1.tar.gz"
    sha256 "3d73febdb6faa00f277c81fb04be7b7586fb96fc3b7f0b9c772dada69a25ede7"
  end

  resource "pandas" do
    url "https://files.pythonhosted.org/packages/88/d9/ecf715f34c73ccb1d8ceb82fc01cd1028a65a5f6dbc57bfa6ea155119058/pandas-2.2.2.tar.gz"
    sha256 "9e79019aba43cb4fda9e4d983f8e88ca0373adbb697ae9c6c43093218de28b54"
  end

  resource "prometheus-api-client" do
    url "https://files.pythonhosted.org/packages/09/a5/861a150ce50953c7bda35224a666c9fc073a14677e66d31ecb8873f10350/prometheus_api_client-0.7.2.tar.gz"
    sha256 "ddc79ca905c6001aac31a15c42d362d410ce38847e762cecc56edc79c6012e05"
  end

  resource "prometrix" do
    url "https://files.pythonhosted.org/packages/a8/e3/9501f37f8fb8d1d96ba97840a1aff67130ff61de2d41c3c25e7fa0bd61ed/prometrix-0.2.12.tar.gz"
    sha256 "7f661a86c98a1312180522c0583566ca37f0e87c97d1de67818a90e431e622e2"
  end

  resource "pyasn1" do
    url "https://files.pythonhosted.org/packages/88/7e/3c0da41061a2021cac7cd524fd57092adbe5b515e8bf9005702e366802e2/pyasn1-0.6.5.tar.gz"
    sha256 "6b11616a6bcf3a40e635f082bb232fa57b5e0dd7f517bd7ddd69ec3794508a47"
  end

  resource "pyasn1-modules" do
    url "https://files.pythonhosted.org/packages/e9/e6/78ebbb10a8c8e4b61a59249394a4a594c1a7af95593dc933a349c8d00964/pyasn1_modules-0.4.2.tar.gz"
    sha256 "677091de870a80aae844b1ca6134f54652fa2c8c5a52aa396440ac3106e941e6"
  end

  resource "pydantic" do
    url "https://files.pythonhosted.org/packages/d4/b8/f18f20a72ff39cb32bfa2900308b5e2eb760d085aa060483a0530f5d1b71/pydantic-1.10.27.tar.gz"
    sha256 "62906b7ca1237ceefb3db38276417286ee0cd2c81720a6b8932cc57bfeba496a"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/79/ed/5d12f19e8ad5e6a2ba0e1e10cdb1de6ee77a266065dc893645412aeb82bc/pygments-2.21.1.tar.gz"
    sha256 "53c6f74de0141a082ac434e208b3f467b4698804b75b40e5e1570f331b04243d"
  end

  resource "python-dateutil" do
    url "https://files.pythonhosted.org/packages/66/c0/0c8b6ad9f17a802ee498c46e004a0eb49bc148f2fd230864601a86dcf6db/python-dateutil-2.9.0.post0.tar.gz"
    sha256 "37dd54208da7e1cd875388217d5e00ebd4179249f90fb72437e91a35459a0ad3"
  end

  resource "python-json-logger" do
    url "https://files.pythonhosted.org/packages/9e/de/d3144a0bceede957f961e975f3752760fbe390d57fbe194baf709d8f1f7b/python_json_logger-3.3.0.tar.gz"
    sha256 "12b7e74b17775e7d565129296105bbe3910842d9d0eb083fc83a6a617aa8df84"
  end

  resource "pytz" do
    url "https://files.pythonhosted.org/packages/f5/b0/168030b0bfcc334cf09fa3313afdb888d892c8a0027324683d1de0ec277e/pytz-2026.6.tar.gz"
    sha256 "3b0fc2727707663d6e517936f444fd8a8b240f1fc32f4bf7ee03274245945284"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/cd/e5/af35f7ea75cf72f2cd079c95ee16797de7cd71f29ea7c68ae5ce7be1eda0/PyYAML-6.0.1.tar.gz"
    sha256 "bfdf460b1736c775f2ba9f6a92bca30bc2095067b8a9d77876d1fad6cc3b4a43"
  end

  resource "regex" do
    url "https://files.pythonhosted.org/packages/ea/c3/93184f4accc22cb9d081fc298483da4d2d8be22c546933b423d806fef0e5/regex-2026.12.25.tar.gz"
    sha256 "2a8f5a70259819ff8c10f2065eb28219e9ae30b2faffd85282203d331636bc4f"
  end

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"
  end

  resource "requests-oauthlib" do
    url "https://files.pythonhosted.org/packages/42/f2/05f29bc3913aea15eb670be136045bf5c5bbf4b99ecb839da9b422bb2c85/requests-oauthlib-2.0.0.tar.gz"
    sha256 "b3dffaebd884d8cd778494369603a9e7b58d29111bf6b41bdc2dcd87203af4e9"
  end

  resource "rich" do
    url "https://files.pythonhosted.org/packages/11/23/814edf09ec6470d52022b9e95c23c1bef77f0bc451761e1504ebd09606d3/rich-12.6.0.tar.gz"
    sha256 "ba3a3775974105c221d31141f2c116f4fd65c5ceb0698657a11e9f295ec93fd0"
  end

  resource "rsa" do
    url "https://files.pythonhosted.org/packages/da/8a/22b7beea3ee0d44b1916c0c1cb0ee3af23b700b6da9f04991899d0c555d4/rsa-4.9.1.tar.gz"
    sha256 "e7bdbfdb5497da4c07dfd35530e1a902659db6ff241e39d9953cad06ebd0ae75"
  end

  resource "s3transfer" do
    url "https://files.pythonhosted.org/packages/47/f9/03a60ad391a66115dd45ffc4b34195d472db5722918aef9e097714fa05e4/s3transfer-0.19.5.tar.gz"
    sha256 "7678443a7355e24cf8ccd23626211aa95080518465c5a89e8b2e74e3989e40bb"
  end

  resource "setuptools" do
    url "https://files.pythonhosted.org/packages/34/26/f5d29e25ffdb535afef2d35cdb55b325298f96debd670da4c325e08d70f4/setuptools-83.0.0.tar.gz"
    sha256 "025bccbbf0fa05b6192bc64ae1e7b16e001fd6d6d4d5de03c97b1c1ade523bef"
  end

  resource "shellingham" do
    url "https://files.pythonhosted.org/packages/58/15/8b3609fd3830ef7b27b655beb4b4e9c62313a4e8da8c676e142cc210d58e/shellingham-1.5.4.tar.gz"
    sha256 "8dbca0739d487e5bd35ab3ca4b36e11c4078f3a234bfce294b0a0291363404de"
  end

  resource "six" do
    url "https://files.pythonhosted.org/packages/94/e7/b2c673351809dca68a0e064b6af791aa332cf192da575fd474ed7d6f16a2/six-1.17.0.tar.gz"
    sha256 "ff70335d468e7eb6ec65b95b99d3a2836546063f63acc5171de367e834932a81"
  end

  resource "slack-sdk" do
    url "https://files.pythonhosted.org/packages/d8/53/78e1ef1c7597c179027795b65b76c6d3148c5d5646e91ebab4856401c9ba/slack_sdk-3.53.0.tar.gz"
    sha256 "ff29e1276e021bf28450269b8035561e9004f2cee4a219c2a3d0ba0fd5744259"
  end

  resource "tenacity" do
    url "https://files.pythonhosted.org/packages/82/9e/497c1c8ebe5a5b5d1d4a7511aea22c0bb1a97e3170d98abdef0e1b34265a/tenacity-9.2.1.tar.gz"
    sha256 "a606b5c808d0cded4a359d5b9932d867ff2a6a6b64d37350260fd01bbdf83839"
  end

  resource "typer" do
    url "https://files.pythonhosted.org/packages/e1/45/bcbc581f87c8d8f2a56b513eb994d07ea4546322818d95dc6a3caf2c928b/typer-0.7.0.tar.gz"
    sha256 "ff797846578a9f2a201b53442aedeb543319466870fbe1c701eab66dd7681165"
  end

  resource "typing-extensions" do
    url "https://files.pythonhosted.org/packages/f6/cc/6253133b5bb138fc3306cebfbda2c520f545d36b5be2c7255cc528bb45d6/typing_extensions-4.16.0.tar.gz"
    sha256 "dc983d19a509c94dba722ee6abd33940f7c05a89e243c47e907eb4db6f1a43e5"
  end

  resource "tzdata" do
    url "https://files.pythonhosted.org/packages/7a/29/6a1391d31cd00ff9e927215a224a880e1e84e826b64ba80a499e51c074d8/tzdata-2026.6.tar.gz"
    sha256 "85d2cd9c09f81f0bb29db27759fc83af4f1e620efb814f8c5bf8b4cc4feece6d"
  end

  resource "tzlocal" do
    url "https://files.pythonhosted.org/packages/d8/89/2bd035df331499589fc92e59375c17c6cea6a500453b2c5f6a6ec9572825/tzlocal-5.4.5.tar.gz"
    sha256 "ba976898bad27945178c9ca25c222c19e322b30c10342b9f40b46714f70d2d5f"
  end

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/d4/a4/bbf89623456fed491a6620fb1983795ae40d3bdd29baa3816895f4047240/urllib3-2.8.1.tar.gz"
    sha256 "e7d3300530d62cdca7358781619e2d9ec169098e948ec0a2c5bef45b652f6b95"
  end

  resource "websocket-client" do
    url "https://files.pythonhosted.org/packages/d8/cb/a5abcc2891249f393827c650c6296660ce40374ac22d99ab9aea41f9d2a2/websocket_client-1.9.2.tar.gz"
    sha256 "0fcb57545848be86992e128218fd96dd87a6769ffdb1a968dff79632b85604d0"
  end

  resource "zipp" do
    url "https://files.pythonhosted.org/packages/30/21/093488dfc7cc8964ded15ab726fad40f25fd3d788fd741cc1c5a17d78ee8/zipp-3.23.1.tar.gz"
    sha256 "32120e378d32cd9714ad503c1d024619063ec28aad2248dc6672ad13edfa5110"
  end

  # pip build isolation must fetch conflicting per-package Cython pins (pyyaml <3.0, pandas ==3.0.5).
  allow_network_access! :build

  def install
    inreplace "pyproject.toml", 'python = ">=3.10,<=3.12.9"', 'python = ">=3.10,<3.13"'

    # Everything is vendored; the system site-packages would only add the `wheel` that python@3.12 ships.
    venv = virtualenv_create(libexec, "python3.12", system_site_packages: false)
    venv.pip_install resources.reject { |r| r.name == "websocket-client" }
    venv.pip_install resource("websocket-client"), build_isolation: false
    venv.pip_install_and_link buildpath
  end

  test do
    output = shell_output("#{bin}/krr simple 2>&1", 1)
    assert_match "Could not load kubernetes configuration", output

    (testpath/"recommend.py").write <<~PYTHON
      import numpy as np
      from robusta_krr.api.models import K8sObjectData, PodData, ResourceAllocations, ResourceType
      from robusta_krr.strategies.simple import SimpleStrategy, SimpleStrategySettings

      workload = K8sObjectData(
          cluster="test", name="web", container="app", pods=[PodData(name="web-1", deleted=False)],
          namespace="default", kind="Deployment", allocations=ResourceAllocations(requests={}, limits={}),
      )
      samples = {"PercentileCPULoader": 0.25, "MaxMemoryLoader": 200, "CPUAmountLoader": 120, "MemoryAmountLoader": 120}
      history = {name: {"web-1": np.array([[0, value]])} for name, value in samples.items()}
      result = SimpleStrategy(SimpleStrategySettings()).run(history, workload)
      print(result[ResourceType.CPU].request, round(result[ResourceType.Memory].request))
    PYTHON
    assert_equal "0.25 230", shell_output("#{libexec}/bin/python recommend.py").chomp

    # Fails when the vendored packages no longer satisfy the requirements of the packaged krr release.
    system "python3.12", "-m", "pip", "--python=#{libexec}/bin/python", "check"
  end
end
