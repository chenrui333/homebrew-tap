class Isd < Formula
  include Language::Python::Virtualenv

  desc "Interactive TUI for managing systemd units"
  homepage "https://kainctl.github.io/isd/"
  url "https://github.com/kainctl/isd/archive/refs/tags/v0.6.3.tar.gz"
  sha256 "cb4a6b0c4ab38d04e754e6fa0af446c339b8d4303a2233cf863d68114ef79de2"
  license "GPL-3.0-or-later"
  head "https://github.com/kainctl/isd.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a750f99020bd24b79cd6cdf92e51b56ccd8295d1281e5922df93beb0448bc6a2"
    sha256 cellar: :any, arm64_linux:  "8680add1d79eac3db64883b101031a8a93caa4788bd44ff551bf3f6d077f6be2"
    sha256 cellar: :any, x86_64_linux: "69fdc0fbb6c8abc2226ef7eb5eeb4b68ea9196cc0ea6e2069b285b71d23660b4"
  end

  depends_on "cython" => :build
  depends_on "python-setuptools" => :build
  depends_on "libyaml"
  depends_on :linux
  depends_on "pydantic" => :no_linkage
  depends_on "python@3.15"

  pypi_packages exclude_packages: %w[pydantic setuptools],
                extra_packages:   %w[
                  calver editables flit-core hatch-fancy-pypi-readme hatch-vcs hatchling packaging pathspec
                  pluggy poetry-core python-sbom-backend setuptools-scm tomlkit trove-classifiers vcs-versioning
                ]

  resource "calver" do
    url "https://files.pythonhosted.org/packages/4a/96/0c57e3e228ffc54074867406b659b197678674f1f0bf600d114965289834/calver-2025.10.20.tar.gz"
    sha256 "c98b376c2424642224d456b2f70c51402343e008c63d204634665e1a2a2835f5"
  end

  resource "editables" do
    url "https://files.pythonhosted.org/packages/82/f8/02a4e9a0cb961b0feeb431ac96b231c157ecdcbbeacafe9e2fdb4b1dde39/editables-0.6.tar.gz"
    sha256 "1163834902381c4613787951c5914800fdf155ae08848a373b8ea5006780977c"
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

  resource "pfzy" do
    url "https://files.pythonhosted.org/packages/d9/5a/32b50c077c86bfccc7bed4881c5a2b823518f5450a30e639db5d3711952e/pfzy-0.3.4.tar.gz"
    sha256 "717ea765dd10b63618e7298b2d98efd819e0b30cd5905c9707223dceeb94b3f1"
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

  resource "pydantic-settings" do
    url "https://files.pythonhosted.org/packages/5b/4f/bc9ffaa137ad0f0b0391632531e089cb0a6cfc879d7ef3185cfc00af60ab/pydantic_settings-2.16.4.tar.gz"
    sha256 "673acf91cd87e608bdebb9fe45796ba643714357299f9484642d5601b145b508"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/79/ed/5d12f19e8ad5e6a2ba0e1e10cdb1de6ee77a266065dc893645412aeb82bc/pygments-2.21.1.tar.gz"
    sha256 "53c6f74de0141a082ac434e208b3f467b4698804b75b40e5e1570f331b04243d"
  end

  resource "python-dotenv" do
    url "https://files.pythonhosted.org/packages/74/26/2fbeedb218a787a5eea551c7532cac4e009f83d689dd2faa0d0353473f86/python_dotenv-1.2.4.tar.gz"
    sha256 "f0d53e69935a851c0dcc78f3ab7aaccd8cabef0b92382b576b824212902873c0"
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

  resource "types-pyyaml" do
    url "https://files.pythonhosted.org/packages/18/79/df1a3d7e28a50ff7410984c9b816030689afa559ae8f37f28f52b7a0e520/types_pyyaml-6.0.12.20261223.tar.gz"
    sha256 "f5aaa733554cdeaa0095d8a4681ac931c11b5966a0f97341f99c94e4a6f4e640"
  end

  resource "typing-extensions" do
    url "https://files.pythonhosted.org/packages/f6/cc/6253133b5bb138fc3306cebfbda2c520f545d36b5be2c7255cc528bb45d6/typing_extensions-4.16.0.tar.gz"
    sha256 "dc983d19a509c94dba722ee6abd33940f7c05a89e243c47e907eb4db6f1a43e5"
  end

  resource "typing-inspection" do
    url "https://files.pythonhosted.org/packages/ff/50/0195198eb1d75bab716bb0a813abea4cc394bfa17a92a189f021a34859af/typing_inspection-0.4.5.tar.gz"
    sha256 "7f16c411e7930dc79596d42ab44672a3fe5f60eb34b781a1647e7872363120c7"
  end

  resource "vcs-versioning" do
    url "https://files.pythonhosted.org/packages/ad/e7/2a691db7d076b75d099fdba1a14cd966931f2aeb591e77f6d22f15097326/vcs_versioning-2.6.0.tar.gz"
    sha256 "22e9159288e2d8bca2fa6f6c31c34c9c66aec157f60e9e526f5d160d2516d60f"
  end

  resource "xdg-base-dirs" do
    url "https://files.pythonhosted.org/packages/0c/d7/e4723658e5a6e36de07c6b11428a83ad6d7cceaa5f28a77ac6dd46bc1565/xdg_base_dirs-6.1.0.tar.gz"
    sha256 "552729eabe55170f285954374f29bb03ba6b6dea10910f48785e69cb95215a06"
  end

  deny_network_access!

  def install
    build_resources = %w[
      calver flit-core editables packaging pathspec poetry-core python-sbom-backend tomlkit trove-classifiers
      vcs-versioning setuptools-scm pluggy hatchling hatch-fancy-pypi-readme hatch-vcs
    ]

    # platformdirs only attaches an SBOM when python-sbom is available; skip that optional step.
    ENV["PYTHON_SBOM_DISABLE"] = "1"
    ENV.append_path "PYTHONPATH", formula_opt_libexec("cython")/Language::Python.site_packages("python3.15")

    venv = virtualenv_create(libexec, "python3.15")
    build_resources.each do |name|
      venv.pip_install resource(name), build_isolation: false
    end

    # Build this pure-Python uv_build project with hatchling instead of compiling uv.
    resource("xdg-base-dirs").stage do
      inreplace "pyproject.toml" do |s|
        s.gsub!(/uv_build[<>=][^"]*/, "hatchling")
        s.gsub! "uv_build", "hatchling.build"
      end
      venv.pip_install Pathname.pwd, build_isolation: false
    end
    installed = [*build_resources, "xdg-base-dirs"]
    venv.pip_install resources.reject { |r| installed.include?(r.name) }, build_isolation: false
    venv.pip_install_and_link buildpath, build_isolation: false

    (share/"applications").install_symlink libexec/"share/applications/isd.desktop"
    %w[128x128 256x256 512x512].each do |size|
      (share/"icons/hicolor"/size/"apps").install_symlink libexec/"share/icons/hicolor"/size/"apps/isd.png"
    end
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    (testpath/"bin/systemctl").write <<~SH
      #!/bin/sh
      case "$*" in
        *list-units*) echo "homebrew-demo.service loaded active running Demo" ;;
      esac
    SH
    chmod 0755, testpath/"bin/systemctl"
    ENV.prepend_path "PATH", testpath/"bin"

    # Run the interface without a terminal and save the screen it draws.
    ENV["TEXTUAL_DRIVER"] = "textual.drivers.headless_driver:HeadlessDriver"
    ENV["TEXTUAL_SCREENSHOT"] = "3"
    ENV["TEXTUAL_SCREENSHOT_FILENAME"] = "screen.svg"
    ENV["COLUMNS"] = "120"
    system bin/"isd"
    assert_match "homebrew-demo.service", (testpath/"screen.svg").read
    assert_path_exists testpath/".cache/isd_tui"/version.to_s
  end
end
