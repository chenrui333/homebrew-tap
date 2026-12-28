class UserScanner < Formula
  include Language::Python::Virtualenv

  desc "Check username availability across multiple popular platforms"
  homepage "https://github.com/kaifcodec/user-scanner"
  url "https://files.pythonhosted.org/packages/6d/d1/e5d943fdbbdc10f68bddb8e3a6cd8a05dca90aae068143e64f9cc67071b4/user_scanner-1.5.2.8.tar.gz"
  sha256 "44ea59de266703762c47c6171409dc6fe1fc8d75b8e7a42a293f401f9807adbb"
  license "MIT"
  head "https://github.com/kaifcodec/user-scanner.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "769674f5d0685deff0bc68d9108f62affed9b38bf9a91813ed4768f2c2f15b43"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "89b4e6639df142729c6015935255c5ab01bff64d50ea8d3a9595f29c715ecedc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "28ffe8a5d26fa43e43a7f53821aa6e6c8e260a499195613ffc44964efecda00f"
    sha256 cellar: :any,                 arm64_linux:   "ee40df3c3293e9c08b0e8fc8e5171bf4dceb5f4aa2719c7e27012ee2fb60bc5d"
    sha256 cellar: :any,                 x86_64_linux:  "42de10d708f3f5f54d4b929b7d66bf1370883d82e2098c0eff6f41f6756a5700"
  end

  depends_on "pkgconf" => :build # for curl-cffi and cffi
  depends_on "certifi" => :no_linkage
  depends_on "libffi"
  depends_on "python@3.13"

  # curl-cffi downloads this prebuilt static library at build time; keep it in sync with
  # `__version__` in curl-cffi's scripts/build.py.
  on_macos do
    on_arm do
      resource "libcurl-impersonate" do
        url "https://github.com/lexiforest/curl-impersonate/releases/download/v2.4.2/libcurl-impersonate-v2.4.2.arm64-macos.tar.gz"
        sha256 "5332abcf61a338c8866f2828cbe0eacda265b370ef68ebeff178a65d7360f05a"

        livecheck do
          skip "Has to match curl-cffi"
        end
      end
    end
    on_intel do
      resource "libcurl-impersonate" do
        url "https://github.com/lexiforest/curl-impersonate/releases/download/v2.4.2/libcurl-impersonate-v2.4.2.x86_64-macos.tar.gz"
        sha256 "3e8bf58301b009e44fbfb37e498a205b8fded75c15abd645e33d756164b95281"

        livecheck do
          skip "Has to match curl-cffi"
        end
      end
    end
  end

  on_linux do
    on_arm do
      resource "libcurl-impersonate" do
        url "https://github.com/lexiforest/curl-impersonate/releases/download/v2.4.2/libcurl-impersonate-v2.4.2.aarch64-linux-gnu.tar.gz"
        sha256 "d89411f9dded53b817e6bd2d6e0b5b570487f2be418ecc9d97088404baebc9ae"

        livecheck do
          skip "Has to match curl-cffi"
        end
      end
    end
    on_intel do
      resource "libcurl-impersonate" do
        url "https://github.com/lexiforest/curl-impersonate/releases/download/v2.4.2/libcurl-impersonate-v2.4.2.x86_64-linux-gnu.tar.gz"
        sha256 "41ef1eabf946270ba55056f5e1505ce28728fc736371a6d1c8810ad6ad2c8dba"

        livecheck do
          skip "Has to match curl-cffi"
        end
      end
    end
  end

  # socksio uses metadata that Flit 4 no longer reads.
  # curl-cffi has to match the libcurl-impersonate version above.
  pypi_packages exclude_packages: "certifi",
                extra_packages:   %w[
                  calver curl-cffi==0.17.1 flit-core<4 hatch-fancy-pypi-readme hatchling packaging pathspec
                  pluggy poetry-core setuptools setuptools-scm tomlkit trove-classifiers vcs-versioning wheel
                ]

  resource "anyio" do
    url "https://files.pythonhosted.org/packages/a1/98/7e457a3b014976887a050561955c0b76e1e7e2d6e27b78ecef2ef80518f2/anyio-4.16.0.tar.gz"
    sha256 "59bb03251907983d1603d27c3087ddb1e93299ea2163adcdba37899a4fb12ffb"
  end

  resource "calver" do
    url "https://files.pythonhosted.org/packages/4a/96/0c57e3e228ffc54074867406b659b197678674f1f0bf600d114965289834/calver-2025.10.20.tar.gz"
    sha256 "c98b376c2424642224d456b2f70c51402343e008c63d204634665e1a2a2835f5"
  end

  resource "cffi" do
    url "https://files.pythonhosted.org/packages/9e/ef/008a1939e372c06329a3fce4279c02f328488f3526744906eeec3da7ad5f/cffi-2.1.1.tar.gz"
    sha256 "dd31f52ea1086513bb9df30f8fcee9b8918323ae067a3d5b78bc826a000712be"
  end

  resource "colorama" do
    url "https://files.pythonhosted.org/packages/d8/53/6f443c9a4a8358a93a6792e2acffb9d9d5cb0a5cfd8802644b7b1c9a02e4/colorama-0.4.6.tar.gz"
    sha256 "08695f5cb7ed6e0531a20572697297273c47b8cae5a63ffc6d6ed5c201be6e44"
  end

  resource "curl-cffi" do
    url "https://files.pythonhosted.org/packages/f9/9f/6768cb0e1d4925ae3e6414d55bbe0292d8bdbf48168f49da79c8a0b36d83/curl_cffi-0.17.1.tar.gz"
    sha256 "ff04c638ce020e3b2925184f83aa7ef8039557b94c0e3dacf39cc6040a59f254"
  end

  resource "flit-core" do
    url "https://files.pythonhosted.org/packages/69/59/b6fc2188dfc7ea4f936cd12b49d707f66a1cb7a1d2c16172963534db741b/flit_core-3.12.0.tar.gz"
    sha256 "18f63100d6f94385c6ed57a72073443e1a71a4acb4339491615d0f16d6ff01b2"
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

  resource "hatchling" do
    url "https://files.pythonhosted.org/packages/7a/f1/e47b937226ae3b093bbd0132eb0b7ee5bfad12c2b5324afd10ae49946b05/hatchling-1.33.0.tar.gz"
    sha256 "4c422bd4d554fcff5de5b73e9596f85e41e9f97f7e553d8f7595ecb31a627bef"
  end

  resource "hpack" do
    url "https://files.pythonhosted.org/packages/26/5b/fcabf6028144a8723726318b07a32c2f3314acdff6265743cf08a344b18e/hpack-4.2.0.tar.gz"
    sha256 "0895cfa3b5531fc65fe439c05eb65144f123bf7a394fcaa56aa423548d8e45c0"
  end

  resource "httpcore" do
    url "https://files.pythonhosted.org/packages/06/94/82699a10bca87a5556c9c59b5963f2d039dbd239f25bc2a63907a05a14cb/httpcore-1.0.9.tar.gz"
    sha256 "6e34463af53fd2ab5d807f399a9b45ea31c3dfa2276f15a2c3f00afff6e176e8"
  end

  resource "httpx" do
    url "https://files.pythonhosted.org/packages/b1/df/48c586a5fe32a0f01324ee087459e112ebb7224f646c0b5023f5e79e9956/httpx-0.28.1.tar.gz"
    sha256 "75e98c5f16b0f35b567856f597f06ff2270a374470a5c2392242528e3e3e42fc"
  end

  resource "hyperframe" do
    url "https://files.pythonhosted.org/packages/e1/6c/ff793f5b8bc5e8548f83a26ef776df7490610cd7a6d0678319b3d6aa4e7b/hyperframe-6.2.1.tar.gz"
    sha256 "658cb6ca4f0e58c48650f696e47f77cb4245c717f0ecb26b07eb6adabdc6f12f"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/f4/93/83426e4c44739bb1a111a50d9bbb4a6153da9626b0a662a5abf646d95a02/idna-3.22.tar.gz"
    sha256 "136575f565152762663bf6bd8c7f11b78fc2e31c9b7bc2305c5a7bc61b7788ed"
  end

  resource "markdown-it-py" do
    url "https://files.pythonhosted.org/packages/d6/42/7307c420a8571c10f5a10ecc9f5cccbb433093f4ba69e03f32efb09e05e6/markdown_it_py-4.4.0.tar.gz"
    sha256 "fd3818d620986c906b06e15cd8d2013a55fe58c948ce1fe6f2ebf926145a0503"
  end

  resource "mdurl" do
    url "https://files.pythonhosted.org/packages/d6/54/cfe61301667036ec958cb99bd3efefba235e65cdeb9c84d24a8293ba1d90/mdurl-0.1.2.tar.gz"
    sha256 "bb413d29f5eea38f31dd4754dd7377d4465116fb207585f97bf925588687c1ba"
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

  resource "pycparser" do
    url "https://files.pythonhosted.org/packages/cb/27/eeb9f307bf07060f3d9f9aa0fb8c15b01bdfded0a941e4b2719c7f94cacd/pycparser-3.12.tar.gz"
    sha256 "f03387877eab82ce01bbdfd0ba7252ee55a90b1c708d5129e2ce915475cf1db6"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/79/ed/5d12f19e8ad5e6a2ba0e1e10cdb1de6ee77a266065dc893645412aeb82bc/pygments-2.21.1.tar.gz"
    sha256 "53c6f74de0141a082ac434e208b3f467b4698804b75b40e5e1570f331b04243d"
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

  resource "socksio" do
    url "https://files.pythonhosted.org/packages/f8/5c/48a7d9495be3d1c651198fd99dbb6ce190e2274d0f28b9051307bdec6b85/socksio-1.0.0.tar.gz"
    sha256 "f88beb3da5b5c38b9890469de67d0cb0f9d494b78b106ca1845f96c10b91c4ac"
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

  resource "wheel" do
    url "https://files.pythonhosted.org/packages/d0/20/50ed6bdf27dec98b568a8ae25dc599f35baa3d9709f9e83fd1edb56b9a90/wheel-0.48.0.tar.gz"
    sha256 "94800765601e9171bf5d58d066e640662842bcedcbab982b2c90787a2c987322"
  end

  deny_network_access!

  def install
    build_resources = %w[
      flit-core
      packaging
      pathspec
      poetry-core
      setuptools
      calver
      cffi
      tomlkit
      trove-classifiers
      vcs-versioning
      setuptools-scm
      pluggy
      hatchling
      hatch-fancy-pypi-readme
      wheel
      pycparser
    ]

    venv = virtualenv_create(libexec, "python3.13")
    build_resources.each do |name|
      venv.pip_install resource(name), build_isolation: false
    end

    libcurl_dir = buildpath/"libcurl-impersonate"
    resource("libcurl-impersonate").stage(libcurl_dir)
    ENV["IMPERSONATE_BUILD_DIR"] = libcurl_dir.to_s
    build_resources << "libcurl-impersonate"
    venv.pip_install resources.reject { |r| build_resources.include?(r.name) }, build_isolation: false
    venv.pip_install_and_link buildpath, build_isolation: false

    # curl-cffi links these libraries statically, and their licences require shipping the notices.
    (pkgshare/"licenses/libcurl-impersonate").install libcurl_dir.glob("LICENSE*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/user-scanner --version")

    usernames = testpath/"usernames.txt"
    usernames.write("alice\n# comment\n\nbob\n")

    (testpath/"test.py").write <<~PY
      import contextlib
      import io
      import sys
      from pathlib import Path
      from unittest.mock import patch

      import certifi
      from curl_cffi import __curl_version__
      from user_scanner.__main__ import main
      from user_scanner.core.result import Result

      def fake_run_user_module(module, target, config, **kwargs):
          return [Result.taken(username=target, site_name="Github", is_email=False)]

      assert Path(certifi.where()).is_file()
      assert "IMPERSONATE" in __curl_version__, __curl_version__

      buffer = io.StringIO()
      with (
          patch("user_scanner.__main__.check_for_updates", lambda: None),
          patch("user_scanner.__main__.print_banner", lambda: None),
          patch("user_scanner.__main__.run_user_module", fake_run_user_module),
          contextlib.redirect_stdout(buffer),
      ):
          sys.argv = ["user-scanner", "-uf", #{usernames.to_s.inspect}, "-m", "github"]
          try:
              main()
              exit_code = 0
          except SystemExit as exc:
              exit_code = exc.code

      output = buffer.getvalue()
      assert exit_code == 0, output
      assert "Loaded 2 usernames" in output, output
      assert "Scan complete." in output, output
    PY

    system libexec/"bin/python", testpath/"test.py"
  end
end
