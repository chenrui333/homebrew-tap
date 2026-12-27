class YtmPlayer < Formula
  include Language::Python::Virtualenv

  desc "YouTube Music TUI client with vim keybindings and synced lyrics"
  homepage "https://github.com/peternaame-boop/ytm-player"
  url "https://github.com/peternaame-boop/ytm-player/archive/refs/tags/v2.3.0.tar.gz"
  sha256 "10e2c5f87fc4b9331aa29dc439531776172cd275f2a43113ca793c97c0b3aedb"
  license "MIT"
  head "https://github.com/peternaame-boop/ytm-player.git", branch: "master"

  # `dev-old-2026-04-17` is a snapshot tag that sorts above the releases.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "dfab466ca1e93ae2d09e66c0be06d1142b95aab080112b85d01444fea955009f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c29bdd16dd4bb91a6d9d4392098c9d8357fed756e8cc5d7d31102b8e53b69529"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "ae908b8316b966e6482d92e63c32e13e5749fd5534db724ccac0f4df1987db40"
    sha256 cellar: :any,                 arm64_linux:   "e9447c1551afe671c7963bb31a7cb7c38a1e127dbe6f9f3942f94ee6973957ed"
    sha256 cellar: :any,                 x86_64_linux:  "8a1e2b1e3a5c9c40c87aa8137ff813f14e33491943ac09041cee582756a1f31d"
  end

  depends_on "certifi" => :no_linkage
  depends_on "mpv"
  depends_on "pillow" => :no_linkage
  depends_on "python@3.14"

  on_macos do
    depends_on "llvm" => :build if DevelopmentTools.clang_build_version <= 1699
  end

  on_linux do
    depends_on "cryptography" => :no_linkage
  end

  fails_with :clang do
    build 1699
    cause "pyobjc-core uses `-fdisable-block-signature-string`"
  end

  pypi_packages exclude_packages: %w[certifi cryptography pillow],
                extra_packages:   %w[
                  calver cython flit-core==3.12.0 hatch-fancy-pypi-readme hatch-vcs hatchling pathspec pluggy
                  poetry-core python-sbom-backend setuptools setuptools-scm tomlkit trove-classifiers
                  vcs-versioning
                ]

  resource "aiosqlite" do
    url "https://files.pythonhosted.org/packages/4e/8a/64761f4005f17809769d23e518d915db74e6310474e733e3593cfc854ef1/aiosqlite-0.22.1.tar.gz"
    sha256 "043e0bd78d32888c0a9ca90fc788b38796843360c855a7262a532813133a0650"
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

  resource "cython" do
    url "https://files.pythonhosted.org/packages/98/de/dff7f5fcfd06a947b16bbd66568e3e8f291cd9a17c35fd04b43b5a7ad3bf/cython-3.3.2.tar.gz"
    sha256 "e789d9fd939b74fb8c572fc2b689e3b14bd141ba95243693a546064c8179a1d3"
  end

  resource "dbus-fast" do
    url "https://files.pythonhosted.org/packages/4c/5b/ce64b8788c10a8bd313c8638b28be5dccdd5c2daf14839f23aff37e0b39d/dbus_fast-5.2.0.tar.gz"
    sha256 "a4a5dddc04b1ade5eb7650d791e2f6fb7c1334595593473914e78a2526ecddda"
  end

  resource "flit-core" do
    url "https://files.pythonhosted.org/packages/69/59/b6fc2188dfc7ea4f936cd12b49d707f66a1cb7a1d2c16172963534db741b/flit_core-3.12.0.tar.gz"
    sha256 "18f63100d6f94385c6ed57a72073443e1a71a4acb4339491615d0f16d6ff01b2"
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

  resource "idna" do
    url "https://files.pythonhosted.org/packages/f4/93/83426e4c44739bb1a111a50d9bbb4a6153da9626b0a662a5abf646d95a02/idna-3.22.tar.gz"
    sha256 "136575f565152762663bf6bd8c7f11b78fc2e31c9b7bc2305c5a7bc61b7788ed"
  end

  resource "jeepney" do
    url "https://files.pythonhosted.org/packages/7b/6f/357efd7602486741aa73ffc0617fb310a29b588ed0fd69c2399acbb85b0c/jeepney-0.9.0.tar.gz"
    sha256 "cf0e9e845622b81e4a28df94c40345400256ec608d0e55bb8a3feaa9163f5732"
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

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "pathspec" do
    url "https://files.pythonhosted.org/packages/5a/82/42f767fc1c1143d6fd36efb827202a2d997a375e160a71eb2888a925aac1/pathspec-1.1.1.tar.gz"
    sha256 "17db5ecd524104a120e173814c90367a96a98d07c45b2e10c2f3919fff91bf5a"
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

  resource "pycryptodomex" do
    url "https://files.pythonhosted.org/packages/f3/c2/f5855412372e47d635599a97c00cfcf9fc40accac9436a11bf9ded19f859/pycryptodomex-3.24.2.tar.gz"
    sha256 "e4dbc29e2575365d15e272f769329106277649aea081e2119cf43d66950f8f8f"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/79/ed/5d12f19e8ad5e6a2ba0e1e10cdb1de6ee77a266065dc893645412aeb82bc/pygments-2.21.1.tar.gz"
    sha256 "53c6f74de0141a082ac434e208b3f467b4698804b75b40e5e1570f331b04243d"
  end

  resource "python-mpv" do
    url "https://files.pythonhosted.org/packages/77/bc/6aa34c8805ff62e2fefc7d171563c60598aac215d5241186031a2c839935/python_mpv-1.0.8.tar.gz"
    sha256 "017fa359da059c831a94c419083491903e6d2f7c81b9841c33c196cabf4b3fe3"
  end

  resource "python-sbom-backend" do
    url "https://files.pythonhosted.org/packages/d7/6a/9751679fadb651ca4566fef14e5c7edad316ef885e6f5f5a089c4ffc5ba6/python_sbom_backend-0.1.2.tar.gz"
    sha256 "2c84213b403651550fe36053b90ef825346d20d69f93f56e835950b824bf13e4"
  end

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"
  end

  resource "rich" do
    url "https://files.pythonhosted.org/packages/c0/8f/0722ca900cc807c13a6a0c696dacf35430f72e0ec571c4275d2371fca3e9/rich-15.0.0.tar.gz"
    sha256 "edd07a4824c6b40189fb7ac9bc4c52536e9780fbbfbddf6f1e2502c31b068c36"
  end

  resource "secretstorage" do
    url "https://files.pythonhosted.org/packages/1c/03/e834bcd866f2f8a49a85eaff47340affa3bfa391ee9912a952a1faa68c7b/secretstorage-3.5.0.tar.gz"
    sha256 "f04b8e4689cbce351744d5537bf6b1329c6fc68f91fa666f60a380edddcd11be"
  end

  resource "setuptools" do
    url "https://files.pythonhosted.org/packages/70/b3/c19426f783614d625699a4b247faf628ea9ab1db228674491767b417f9e1/setuptools-84.2.1.tar.gz"
    sha256 "3ff8b3b5492a0aa66960f4419365a86b84e013070d4313e4d4a6894f5d64d6bc"
  end

  resource "setuptools-scm" do
    url "https://files.pythonhosted.org/packages/85/d8/fc143f88819ccf10ba2388ba86732ee2de193e578234e25a783f6cc14bf7/setuptools_scm-10.3.4.tar.gz"
    sha256 "a69f28bfc245608781205e912faae437c2b2165773afa4e7b979d77447a69dd2"
  end

  resource "textual" do
    url "https://files.pythonhosted.org/packages/00/21/39a76b01bd5eea82a04baaca7580e105d8c59450df03998345bb2cfb307b/textual-8.2.8.tar.gz"
    sha256 "3f106a9fbc73e39dd266c9712432087de78a6d644084c7c241d6a25c3169115b"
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

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/d4/a4/bbf89623456fed491a6620fb1983795ae40d3bdd29baa3816895f4047240/urllib3-2.8.1.tar.gz"
    sha256 "e7d3300530d62cdca7358781619e2d9ec169098e948ec0a2c5bef45b652f6b95"
  end

  resource "vcs-versioning" do
    url "https://files.pythonhosted.org/packages/ad/e7/2a691db7d076b75d099fdba1a14cd966931f2aeb591e77f6d22f15097326/vcs_versioning-2.6.0.tar.gz"
    sha256 "22e9159288e2d8bca2fa6f6c31c34c9c66aec157f60e9e526f5d160d2516d60f"
  end

  resource "yt-dlp" do
    url "https://files.pythonhosted.org/packages/70/4b/123639aafe53ea7809ab37f48ffbaaa455335aa519f48d1bc255119a684b/yt_dlp-2026.12.12.tar.gz"
    sha256 "972667be758bdcecc53a45bd8cadd16b90f36acc8d8e3678bda3edbb7fe44b0a"
  end

  resource "ytmusicapi" do
    url "https://files.pythonhosted.org/packages/47/44/9a028621df690790fe9e9dc511bfa7501439367232e6cac08d0cf5a9fcfa/ytmusicapi-1.12.5.tar.gz"
    sha256 "b31c4b485d47915ef478e46f158dff057f28ca317861b835520e4028ccaad158"
  end

  # The PyObjC metadata cannot be read on Linux, where autobump runs, so these are updated through livecheck instead.
  resource "pyobjc-core" do
    url "https://files.pythonhosted.org/packages/36/5f/b14b6b66a38f628af7a0983728f8d7360f17b68075bcd86631872aa7bb71/pyobjc_core-13.1.tar.gz"
    sha256 "fd73c9020389c325d2045992134a8d89f8f554b46084c8ff36fe05a54bc9996e"

    livecheck do
      url :url
    end
  end

  resource "pyobjc-framework-avfoundation" do
    url "https://files.pythonhosted.org/packages/65/86/ec6e443c174f0e11ce5fe60fe43ced8c84af75cb21057dcbd5ff185e16ff/pyobjc_framework_avfoundation-13.1.tar.gz"
    sha256 "1a6b24d10864da5b80d1a4daccae7152c8de9eb8cb0f09c4ba327ad03a61cfcf"

    livecheck do
      url :url
    end
  end

  resource "pyobjc-framework-cocoa" do
    url "https://files.pythonhosted.org/packages/8d/f9/20f550e334092a7e762fc9a9e8214ea4750b622c08b594c20782910daa31/pyobjc_framework_cocoa-13.1.tar.gz"
    sha256 "2f373dedbfffc236ed2f6278b45ea5f053940e621a486b2e9f4d23a06b06ba22"

    livecheck do
      url :url
    end
  end

  resource "pyobjc-framework-coreaudio" do
    url "https://files.pythonhosted.org/packages/d1/ca/97fb0bfe7a193ea66a198fe4b84f862dce05b09112fd2f812d566bb32d53/pyobjc_framework_coreaudio-13.1.tar.gz"
    sha256 "60ed313619f2edcb9d0d5ba2223fd0361a9e8db136578fe3963b02822c118e81"

    livecheck do
      url :url
    end
  end

  resource "pyobjc-framework-coremedia" do
    url "https://files.pythonhosted.org/packages/64/06/03d13bb96dcf1a83b877a9a32989e9056e0fa5ad3fc6c71fd936e6ba8b1a/pyobjc_framework_coremedia-13.1.tar.gz"
    sha256 "bdfe430324b55c2e99455847261836d9e5086e42156530c0b1bb5009ea83fb08"

    livecheck do
      url :url
    end
  end

  resource "pyobjc-framework-mediaplayer" do
    url "https://files.pythonhosted.org/packages/6a/12/f0642b36cbef87ea0a59b95fa3d2d79f065da72f9f9e38dcd86d8d4e997c/pyobjc_framework_mediaplayer-13.1.tar.gz"
    sha256 "b6424f0f5738b18b6d68dc5eb342291ae6476a05d4065ed2a9c7335fa3c290d3"

    livecheck do
      url :url
    end
  end

  resource "pyobjc-framework-quartz" do
    url "https://files.pythonhosted.org/packages/76/07/8593e98a622f08b80b0d7622d1598be25ccdb506fce1bb38f5d46a2e6aec/pyobjc_framework_quartz-13.1.tar.gz"
    sha256 "08ac31f4193e8f433cadc53d4e3681cc39021c5846de75424a317e51d20885b1"

    livecheck do
      url :url
    end
  end

  deny_network_access!

  def install
    # The SBOM hook of platformdirs' build backend needs a package that its metadata does not declare.
    ENV["PYTHON_SBOM_DISABLE"] = "1"
    ENV["NO_CYTHON_COMPILE"] = "true"
    if OS.mac?
      # Build PyObjC against the SDK that superenv compiles with.
      ENV["SDKROOT"] = MacOS.sdk_path
      ENV.append_to_cflags "-isysroot #{MacOS.sdk_path}"
    end

    build_resources = %w[
      flit-core packaging pathspec poetry-core python-sbom-backend setuptools calver cython tomlkit
      trove-classifiers vcs-versioning setuptools-scm pluggy hatchling hatch-fancy-pypi-readme hatch-vcs
    ]
    other_platform = if OS.mac?
      %w[dbus-fast jeepney secretstorage]
    else
      resources.map(&:name).grep(/^pyobjc-/)
    end

    venv = virtualenv_create(libexec, "python3.14")
    build_resources.each do |name|
      venv.pip_install resource(name), build_isolation: false
    end
    venv.pip_install resources.reject { |r| (build_resources + other_platform).include?(r.name) },
                     build_isolation: false
    venv.pip_install_and_link buildpath, build_isolation: false
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ytm --version 2>&1")

    (testpath/"album_art.py").write <<~PYTHON
      from pathlib import Path
      from ytm_player.ui.widgets.album_art import AlbumArt

      image = Path("#{test_fixtures("test.png")}").read_bytes()
      print(AlbumArt._image_to_half_blocks(image, 2, 1).plain)
    PYTHON
    assert_equal "▀▀", shell_output("#{libexec}/bin/python album_art.py").chomp

    # Media key and desktop integration is silently disabled when these are missing.
    modules = OS.mac? ? "MediaPlayer, Quartz" : "dbus_fast.aio, secretstorage"
    system libexec/"bin/python", "-c", "import #{modules}"
    system "python3.14", "-m", "pip", "--python=#{libexec}/bin/python", "check"
  end
end
