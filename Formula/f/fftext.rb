class Fftext < Formula
  include Language::Python::Virtualenv

  desc "Summarize, explain, fact-check, or translate text using local LLM"
  homepage "https://github.com/kouhxp/fftext"
  url "https://github.com/kouhxp/fftext/archive/958c739ca69b2de84e001cd86d03bed880189b36.tar.gz"
  version "0.3.0"
  sha256 "c17ef0257f9c153f4eec17f02a69240afc14117cad2d076f3e23488fa22b29d5"
  license "Apache-2.0"
  revision 2
  head "https://github.com/kouhxp/fftext.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6f4e87c3749439b66e21989aa6de240a23657eb213ed84d423ec6aea72c93e9a"
    sha256 cellar: :any, arm64_tahoe:   "3e1abe23b9e7d21691f662c50820dd3203eada2ae22f7a77f20a88816e7a00c4"
    sha256 cellar: :any, arm64_sequoia: "70e122d0fbc4d6230fa2e2c374c238a49b51263559dc06900a47a34074a0dfc0"
    sha256 cellar: :any, arm64_linux:   "a0fe7d584f5f167d437571f30de825e8abda3b0c6bfa53a42c826b62fc78f688"
    sha256 cellar: :any, x86_64_linux:  "825af4f0e664207b8e5a3cebb21c94077bb4ba9c352a0399e296f3eb13d3b2e7"
  end

  depends_on "cmake" => :build
  depends_on "maturin" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build # for hf-xet
  depends_on "certifi" => :no_linkage
  depends_on "libomp"
  depends_on "libyaml"
  depends_on "numpy" => :no_linkage
  depends_on "openssl@4"
  depends_on "python@3.14"

  uses_from_macos "perl" => :build
  uses_from_macos "libxml2"
  uses_from_macos "libxslt"

  on_linux do
    depends_on "patchelf" => :build
    depends_on "openblas"
  end

  pypi_packages exclude_packages: %w[certifi numpy],
                extra_packages:   %w[
                  calver cython dunamai flit-core==3.12.0 hatch-fancy-pypi-readme hatch-vcs hatchling pathspec
                  pluggy poetry-core python-sbom-backend scikit-build-core setuptools setuptools-scm tomlkit
                  trove-classifiers uv-dynamic-versioning vcs-versioning
                ]

  resource "anyio" do
    url "https://files.pythonhosted.org/packages/a1/98/7e457a3b014976887a050561955c0b76e1e7e2d6e27b78ecef2ef80518f2/anyio-4.16.0.tar.gz"
    sha256 "59bb03251907983d1603d27c3087ddb1e93299ea2163adcdba37899a4fb12ffb"
  end

  resource "beautifulsoup4" do
    url "https://files.pythonhosted.org/packages/43/65/318323f98dbee45d42dff61d8f047181bc6f2268a9068cfad035a46be5af/beautifulsoup4-4.15.0.tar.gz"
    sha256 "288e3ca7d54b06f2ac191970bc275c1939cb46d450b255bf6718b04aa37ab4f7"
  end

  resource "calver" do
    url "https://files.pythonhosted.org/packages/4a/96/0c57e3e228ffc54074867406b659b197678674f1f0bf600d114965289834/calver-2025.10.20.tar.gz"
    sha256 "c98b376c2424642224d456b2f70c51402343e008c63d204634665e1a2a2835f5"
  end

  resource "chardet" do
    url "https://files.pythonhosted.org/packages/f3/0d/f7b6ab21ec75897ed80c17d79b15951a719226b9fababf1e40ea74d69079/chardet-5.2.0.tar.gz"
    sha256 "1b3b6ff479a8c414bc3fa2c0852995695c4a026dcd6d0633b2dd092ca39c1cf7"
  end

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "cssselect" do
    url "https://files.pythonhosted.org/packages/72/0a/c3ea9573b1dc2e151abfe88c7fe0c26d1892fe6ed02d0cdb30f0d57029d5/cssselect-1.3.0.tar.gz"
    sha256 "57f8a99424cfab289a1b6a816a43075a4b00948c86b4dcf3ef4ee7e15f7ab0c7"
  end

  resource "cython" do
    url "https://files.pythonhosted.org/packages/98/de/dff7f5fcfd06a947b16bbd66568e3e8f291cd9a17c35fd04b43b5a7ad3bf/cython-3.3.2.tar.gz"
    sha256 "e789d9fd939b74fb8c572fc2b689e3b14bd141ba95243693a546064c8179a1d3"
  end

  resource "diskcache" do
    url "https://files.pythonhosted.org/packages/1b/6b/06b84518f61ca6f965c2b68c46d2b2ee90121eff18f101d8a3f59c94d4a3/diskcache-5.6.4.tar.gz"
    sha256 "2aef168044f9ca1323b7771423b60f63af912430795f82e868891bf4f2f0a21c"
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

  resource "fsspec" do
    url "https://files.pythonhosted.org/packages/77/cd/9be253869fc42e764de7f3dedd6969af7d44ff9c3375214a3442a6f3fc08/fsspec-2026.9.0.tar.gz"
    sha256 "0f08147951c8cb31d844c3547d631053b127863b60be04cf06e121333ee0e2fe"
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

  resource "httpcore2" do
    url "https://files.pythonhosted.org/packages/b0/7d/326e14a6cefea596280dabd176cdd5c3dc81eb26e5df68105b74c6015661/httpcore2-2.18.2.tar.gz"
    sha256 "a794e9d7aecebfa87b67cb0d1b4db07eb307ffb7775c6c95c7f9de2e7b1c791d"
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

  resource "jinja2" do
    url "https://files.pythonhosted.org/packages/df/bf/f7da0350254c0ed7c72f3e33cef02e048281fec7ecec5f032d4aac52226b/jinja2-3.1.6.tar.gz"
    sha256 "0137fb05990d35f1275a587e9aee6d56da821fc83491a0fb838183be43f66d6d"
  end

  resource "llama-cpp-python" do
    url "https://files.pythonhosted.org/packages/6c/50/e3eba8a25c3927659da15d80bdc3f5ce8692f4f7cda16eeabde5185e1164/llama_cpp_python-0.3.38.tar.gz"
    sha256 "0570c9736b5e2a239b651da18687238eeba7fc2369dcdfd8cbb009dc1321e23f"
  end

  resource "lxml" do
    url "https://files.pythonhosted.org/packages/7c/b6/bf9f4746ced527642368ca56a9afe7f8c640fbf672c0f3d64d90f3d4a11f/lxml-6.2.1.tar.gz"
    sha256 "6cb01e7459e7a99d0e446ef323ec4e2c50549407d606756d1ed5f3e0dc82b8c6"
  end

  resource "lxml-html-clean" do
    url "https://files.pythonhosted.org/packages/a1/ca/c5c1048aa04588c7beb237868aa66ad9aa16c7ea184f6ff68128175d6b22/lxml_html_clean-0.4.9.tar.gz"
    sha256 "772de9c3cc2e6d4ae0e32268626f3021fa76851574bfcdd177cea652db5e780c"
  end

  resource "markupsafe" do
    url "https://files.pythonhosted.org/packages/38/9b/e422a865e1d5d57d0e509b4e0bf1c1a70a7f6382c29a5aa428df994c8bc8/markupsafe-3.0.4.tar.gz"
    sha256 "2e9ad7dd851bf45fab9f75cbff4cb493fee9979e8d8c7c9c3ee119022518edd6"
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

  resource "python-sbom-backend" do
    url "https://files.pythonhosted.org/packages/d7/6a/9751679fadb651ca4566fef14e5c7edad316ef885e6f5f5a089c4ffc5ba6/python_sbom_backend-0.1.2.tar.gz"
    sha256 "2c84213b403651550fe36053b90ef825346d20d69f93f56e835950b824bf13e4"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
    sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
  end

  resource "readability-lxml" do
    url "https://files.pythonhosted.org/packages/e9/fb/e7c40afabd660f121fca9f0993e39dc042974c80a6c04ec4b27d7fbd7323/readability_lxml-0.9.tar.gz"
    sha256 "f7a5f88ee194ed6c5aa36d14593fbfb20c5d7bb8f3f5bc57734288d45a5abe26"
  end

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"
  end

  resource "scikit-build-core" do
    url "https://files.pythonhosted.org/packages/04/59/276828dd7f3628a4df0080838e8f4090c28ae1afaa631a631db525271a19/scikit_build_core-1.2.1.tar.gz"
    sha256 "551b512ec95dcaf83d9b7cbdbf75f3c48a32f957a0c276a278acbe026c1639d3"
  end

  resource "setuptools" do
    url "https://files.pythonhosted.org/packages/70/b3/c19426f783614d625699a4b247faf628ea9ab1db228674491767b417f9e1/setuptools-84.2.1.tar.gz"
    sha256 "3ff8b3b5492a0aa66960f4419365a86b84e013070d4313e4d4a6894f5d64d6bc"
  end

  resource "setuptools-scm" do
    url "https://files.pythonhosted.org/packages/85/d8/fc143f88819ccf10ba2388ba86732ee2de193e578234e25a783f6cc14bf7/setuptools_scm-10.3.4.tar.gz"
    sha256 "a69f28bfc245608781205e912faae437c2b2165773afa4e7b979d77447a69dd2"
  end

  resource "soupsieve" do
    url "https://files.pythonhosted.org/packages/57/81/cca525e61310a48ce0e1e52e91e6decd9dbdf3c2c349ff650a97fb401378/soupsieve-4.1.6.tar.gz"
    sha256 "7bf8e1f92ffd3fffa5ed6e6bea5522ffebb7ea54e1d50e53552f3f5973bd6290"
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

  deny_network_access!

  def fetch
    resource("hf-xet").stage do
      cd "hf_xet" do
        system "cargo", "fetch", "--locked"
      end
    end
  end

  def install
    ENV.append_to_rustflags "-C link-arg=-Wl,-undefined,dynamic_lookup" if OS.mac?

    cmake_args = %w[
      -DGGML_BLAS=ON
      -DGGML_CCACHE=OFF
      -DGGML_NATIVE=OFF
    ]
    if OS.mac?
      cmake_args << "-DGGML_METAL=ON"
      # llama-common is installed outside the Python wrapper's target-specific rpath setup.
      cmake_args << "-DCMAKE_INSTALL_RPATH=@loader_path"
    else
      cmake_args += %w[
        -DGGML_METAL=OFF
        -DGGML_BLAS_VENDOR=OpenBLAS
      ]
    end
    ENV["CMAKE_ARGS"] = cmake_args.join(" ")
    ENV["FORCE_CMAKE"] = "1"

    # The SBOM hook of filelock's build backend needs a package that its metadata does not declare.
    ENV["PYTHON_SBOM_DISABLE"] = "1"
    ENV["NO_CYTHON_COMPILE"] = "true"

    build_resources = %w[
      flit-core packaging pathspec poetry-core dunamai python-sbom-backend setuptools calver cython markupsafe
      jinja2 tomlkit trove-classifiers vcs-versioning setuptools-scm pluggy hatchling hatch-fancy-pypi-readme
      hatch-vcs scikit-build-core uv-dynamic-versioning
    ]
    ENV.prepend_path "PATH", formula_opt_bin("rust")
    ENV.append_path "PYTHONPATH", formula_opt_prefix("maturin")/Language::Python.site_packages("python3.14")
    ENV["CARGO_NET_OFFLINE"] = "true"
    ENV["PYYAML_FORCE_LIBYAML"] = "1"
    ENV.append "CPPFLAGS", "-I#{formula_opt_include("libyaml")}"
    ENV.append "LDFLAGS", "-L#{formula_opt_lib("libyaml")}"

    venv = virtualenv_create(libexec, "python3.14")
    build_resources.each do |name|
      venv.pip_install resource(name), build_isolation: false
    end
    venv.pip_install resources.reject { |r| build_resources.include?(r.name) || r.name == "hf-xet" },
                     build_isolation: false

    resource("hf-xet").stage do
      # Keep Rustls/AWS-LC and SHA assembly intact. Only the assembler needs crypto
      # instructions: do not raise the C/Rust CPU floor or change GGML's portable flags.
      cflags = ENV["CFLAGS"]
      cflags = "#{cflags} -Wa,-march=armv8-a+crypto" if OS.linux? && Hardware::CPU.arm?
      with_env(CFLAGS: cflags) do
        # AWS-LC's jitter entropy must not be optimized. Both settings are restored.
        ENV.O0 do
          venv.pip_install Pathname.pwd, build_isolation: false
        end
      end
    end

    venv.pip_install_and_link buildpath, build_isolation: false

    if OS.linux?
      site_packages = libexec/Language::Python.site_packages("python3.14")
      llama_libdirs = [
        site_packages/"lib",
        site_packages/"llama_cpp/lib",
      ]
      llama_libdirs.each do |libdir|
        libdir.glob("*.so*").each do |shared_library|
          rpaths = ["$ORIGIN", *llama_libdirs.map(&:to_s)]
          rpaths += Utils.safe_popen_read("patchelf", "--print-rpath", shared_library).chomp.split(":")
          system "patchelf", "--set-rpath", rpaths.uniq.join(":"), shared_library
        end
      end
    end
  end

  test do
    # FIXME: Upstream has no version flag; --version follows the model-loading legacy path.
    system libexec/"bin/python", "-c", <<~PYTHON
      import importlib.metadata as metadata
      assert metadata.version("fftext") == "#{version}"
    PYTHON

    (testpath/"input.txt").write "hello from Homebrew"
    # Importing these APIs only loads the library and sets its logger. Backend registration
    # (and Metal device initialization) is deferred until a Llama instance is constructed.
    system libexec/"bin/python", "-c", <<~PYTHON
      from main import resolve_input, _extract_lang_flag
      from llm import clip, strip_thinking
      from readability import Document
      from lxml import etree, html
      from lxml.html.clean import Cleaner
      import yaml

      assert resolve_input("input.txt") == ("hello from Homebrew", "input.txt")
      assert resolve_input("a" * 300) == ("a" * 300, "<string>")
      assert _extract_lang_flag(["--lang=French", "input.txt"]) == ("French", ["input.txt"])
      assert clip("short text") == ("short text", False)
      clipped, truncated = clip("a" * 300, budget=100)
      assert truncated and "...[truncated]..." in clipped
      assert strip_thinking("<think>internal</think>answer") == "answer"

      article = "<html><head><title>Homebrew</title></head><body><article>" + (
          "<p>Homebrew builds native libraries from source for local text processing.</p>" * 10
      ) + "</article></body></html>"
      assert "Homebrew builds" in html.fromstring(Document(article).summary()).text_content()
      assert "script" not in Cleaner().clean_html("<p>hello<script>bad()</script></p>")
      stylesheet = etree.XML(b'<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">'
                             b'<xsl:template match="/"><result><xsl:value-of select="root"/></result>'
                             b'</xsl:template></xsl:stylesheet>')
      assert etree.XSLT(stylesheet)(etree.XML(b"<root>Homebrew</root>")).getroot().text == "Homebrew"
      assert yaml.__with_libyaml__
      assert yaml.load("value: 42", Loader=yaml.CSafeLoader) == {"value": 42}
    PYTHON

    assert_match "--lang needs a value", shell_output("#{bin}/fftext translate --lang 2>&1", 2)
    system formula_opt_bin("python@3.14")/"python3.14", "-m", "pip",
           "--python", libexec/"bin/python", "check"
  end
end
