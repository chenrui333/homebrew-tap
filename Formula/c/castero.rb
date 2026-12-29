class Castero < Formula
  include Language::Python::Virtualenv

  desc "TUI podcast client"
  homepage "https://github.com/xgi/castero"
  url "https://github.com/xgi/castero/archive/refs/tags/v0.9.5.tar.gz"
  sha256 "0615e8809e66e51f87a7e4e7e8ce3ab5542e7fdd68b22df31ec2cdd5f8e103a9"
  license "MIT"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "780ba01916c8f462ebcb00bd4f84187df1076a42ad572cc10ba1368843251c0e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "68cfb4e792aed4a8c05791091df2c1ef44a297c719280912b922484134dd8843"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "49718ec7883ebdebb4f1c6e80e484be74fcbc83e6ca5c49004c811badd55a090"
    sha256 cellar: :any,                 arm64_linux:   "dd9d98b85956c171a4e10fc4e2efe597b4b10a66e0b68ffb6217563cbbbcc672"
    sha256 cellar: :any,                 x86_64_linux:  "17f672ccdf46c2bcc3d8006d9cdff2926e591bbfaa0a26dc9df6eb789249d18b"
  end

  depends_on "cython" => :build
  depends_on "python-setuptools" => :build
  depends_on "certifi" => :no_linkage
  depends_on "mpv"
  depends_on "python@3.15"

  uses_from_macos "libffi"
  uses_from_macos "libxml2"
  uses_from_macos "libxslt"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  pypi_packages exclude_packages: %w[certifi setuptools],
                extra_packages:   %w[
                  calver cffi flit-core hatch-vcs hatchling packaging pathspec pluggy poetry-core pycparser
                  setuptools-scm tomlkit trove-classifiers vcs-versioning
                ]

  resource "beautifulsoup4" do
    url "https://files.pythonhosted.org/packages/43/65/318323f98dbee45d42dff61d8f047181bc6f2268a9068cfad035a46be5af/beautifulsoup4-4.15.0.tar.gz"
    sha256 "288e3ca7d54b06f2ac191970bc275c1939cb46d450b255bf6718b04aa37ab4f7"
  end

  resource "calver" do
    url "https://files.pythonhosted.org/packages/4a/96/0c57e3e228ffc54074867406b659b197678674f1f0bf600d114965289834/calver-2025.10.20.tar.gz"
    sha256 "c98b376c2424642224d456b2f70c51402343e008c63d204634665e1a2a2835f5"
  end

  resource "cffi" do
    url "https://files.pythonhosted.org/packages/9e/ef/008a1939e372c06329a3fce4279c02f328488f3526744906eeec3da7ad5f/cffi-2.1.1.tar.gz"
    sha256 "dd31f52ea1086513bb9df30f8fcee9b8918323ae067a3d5b78bc826a000712be"
  end

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"
  end

  resource "cjkwrap" do
    url "https://files.pythonhosted.org/packages/43/e7/6289123edb86eef09d43ece0648c2eb71d860f020ae17b2c7a52ffa8bbe9/CJKwrap-2.2.tar.gz"
    sha256 "a2c7d2e527a0e89865ac2e6e73f198b829b871c826f34eeb4efb09669e1ec0ac"
  end

  resource "flit-core" do
    url "https://files.pythonhosted.org/packages/69/59/b6fc2188dfc7ea4f936cd12b49d707f66a1cb7a1d2c16172963534db741b/flit_core-3.12.0.tar.gz"
    sha256 "18f63100d6f94385c6ed57a72073443e1a71a4acb4339491615d0f16d6ff01b2"
  end

  resource "gevent" do
    url "https://files.pythonhosted.org/packages/2b/ac/dd3137ae695aef399373088c84c66398f3eac597fba542f0a22280bc21d6/gevent-26.9.0.tar.gz"
    sha256 "4dd4703d71737a456c1c9df5cd43a82934e5b10c87549caa02495f487d1ef0b1"
  end

  resource "greenlet" do
    url "https://files.pythonhosted.org/packages/3e/6e/0091f175ccd02b02bc8811bbcbcc6ac2e980be116e3b2f7a736ca322bf84/greenlet-3.5.6.tar.gz"
    sha256 "8e67c43bdfc88d5fee6db0d3e40175b362fc95fb85f0412d233b9b203c53a575"
  end

  resource "grequests" do
    url "https://files.pythonhosted.org/packages/8a/6a/95616ce27c8b7c58f7dd0e5eba61ac873ecaae082d73e515904803fe73e7/grequests-0.7.0.tar.gz"
    sha256 "5c33f14268df5b8fa1107d8537815be6febbad6ec560524d6a404b7778cf6ba6"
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

  resource "lxml" do
    url "https://files.pythonhosted.org/packages/7c/b6/bf9f4746ced527642368ca56a9afe7f8c640fbf672c0f3d64d90f3d4a11f/lxml-6.2.1.tar.gz"
    sha256 "6cb01e7459e7a99d0e446ef323ec4e2c50549407d606756d1ed5f3e0dc82b8c6"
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

  resource "python-mpv" do
    url "https://files.pythonhosted.org/packages/77/bc/6aa34c8805ff62e2fefc7d171563c60598aac215d5241186031a2c839935/python_mpv-1.0.8.tar.gz"
    sha256 "017fa359da059c831a94c419083491903e6d2f7c81b9841c33c196cabf4b3fe3"
  end

  resource "python-vlc" do
    url "https://files.pythonhosted.org/packages/4b/5b/f9ce6f0c9877b6fe5eafbade55e0dcb6b2b30f1c2c95837aef40e390d63b/python_vlc-3.0.21203.tar.gz"
    sha256 "52d0544b276b11e58b6c0b748c3e0518f94f74b1b4cd328c83a59eacabead1ec"
  end

  resource "pytz" do
    url "https://files.pythonhosted.org/packages/f5/b0/168030b0bfcc334cf09fa3313afdb888d892c8a0027324683d1de0ec277e/pytz-2026.6.tar.gz"
    sha256 "3b0fc2727707663d6e517936f444fd8a8b240f1fc32f4bf7ee03274245945284"
  end

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"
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

  resource "zope-event" do
    url "https://files.pythonhosted.org/packages/93/41/faa10af34d48d9cd6fa0249a1162943ad84a9590bd1a06939981e6640416/zope_event-6.2.tar.gz"
    sha256 "b97d5d6327067ee6b9dfcbdf606ade9ade70991e19c162e808ea39e5fcf0f8d3"
  end

  resource "zope-interface" do
    url "https://files.pythonhosted.org/packages/de/ff/a1f0021a26033da0df223fd05a7455d6d2881b67daf2c6dc897b4fe0a427/zope_interface-8.7.tar.gz"
    sha256 "0b47b62e8d0d99b24bcdd32f4f2120425e5019c3bee2ad69a0e1d75737487a96"
  end

  deny_network_access!

  def install
    build_resources = %w[
      calver flit-core greenlet packaging pathspec poetry-core pycparser cffi tomlkit trove-classifiers
      vcs-versioning setuptools-scm pluggy hatchling hatch-vcs
    ]

    # gevent and lxml are built with Homebrew's Cython.
    ENV.append_path "PYTHONPATH", formula_opt_libexec("cython")/Language::Python.site_packages("python3.15")

    venv = virtualenv_create(libexec, "python3.15")
    build_resources.each do |name|
      venv.pip_install resource(name), build_isolation: false
    end

    resource("python-mpv").stage do
      # Use Homebrew's libmpv, which is outside the default library search path on Linux.
      libmpv = formula_opt_lib("mpv")/shared_library("libmpv")
      inreplace "mpv.py", "ctypes.util.find_library('mpv')", "'#{libmpv}'"
      venv.pip_install Pathname.pwd, build_isolation: false
    end

    # execute_command inserts titles and links from podcast feeds into a shell command, so a feed could run
    # its own commands. Split the setting first and start the program without a shell. Upstream is archived.
    inreplace "castero/display.py" do |s|
      s.gsub! "import subprocess\n", "import shlex\nimport subprocess\n"
      s.gsub! <<-OLD, <<-NEW
        command = (
            Config["execute_command"]
            .replace("{file}", episode.enclosure)
            .replace("{title}", episode.title)
            .replace("{description}", episode.description)
            .replace("{link}", episode.link)
            .replace("{pubdate}", episode.pubdate)
            .replace("{copyright}", episode.copyright)
        )
        subprocess.Popen(command, shell=True)
      OLD
        command = [
            arg
            .replace("{file}", episode.enclosure)
            .replace("{title}", episode.title)
            .replace("{description}", episode.description)
            .replace("{link}", episode.link)
            .replace("{pubdate}", episode.pubdate)
            .replace("{copyright}", episode.copyright)
            for arg in shlex.split(Config["execute_command"])
        ]
        if command:
            subprocess.Popen(command)
      NEW
    end
    # Importing python-mpv loads libmpv and checks its ABI. Don't start a second player just to probe it.
    inreplace "castero/players/mpvplayer.py", "            mpv.MPV()\n", ""
    inreplace "castero/templates/castero.conf",
              "The client executes the text you enter as a shell command. Use with caution!",
              "The command runs without a shell, so pipes and variables do not work."

    installed = [*build_resources, "python-mpv"]
    venv.pip_install resources.reject { |r| installed.include?(r.name) }, build_isolation: false
    venv.pip_install_and_link buildpath, build_isolation: false

    # CJKwrap is LGPL-3.0, but its Python package leaves the license files out.
    resource("cjkwrap").stage do
      (doc/"licenses/cjkwrap").install "licenses/COPYING", "licenses/COPYING.LESSER", "licenses/LICENSE.Python"
    end
  end

  def caveats
    <<~EOS
      The upstream project is archived, so castero will not receive further updates.

      For safety, execute_command runs without a shell in this package. Pipes,
      redirections and variables do not work there; use a script instead.
    EOS
  end

  test do
    # Castero only imports this file when it runs for the first time.
    (testpath/".local/share/castero/feeds").write <<~JSON
      {"https://example.com/feed.xml": {
        "title": "Homebrew Podcast", "description": "Brewing", "link": "https://example.com",
        "last_build_date": "", "copyright": "",
        "episodes": [{"title": "One", "description": "", "link": "", "pubdate": "", "copyright": "",
                      "enclosure": "https://example.com/1.mp3"}]
      }}
    JSON
    assert_match "Exported 1 feeds", shell_output("#{bin}/castero --export feeds.opml")
    opml = (testpath/"feeds.opml").read
    assert_match 'text="Homebrew Podcast"', opml
    assert_match 'xmlUrl="https://example.com/feed.xml"', opml

    assert_match version.to_s, shell_output("#{bin}/castero --version")

    # Text from a feed must reach the configured command as data.
    (testpath/"execute.py").write <<~PYTHON
      import time
      from pathlib import Path
      from types import SimpleNamespace
      from castero import display

      fields = ["title", "description", "link", "pubdate", "copyright"]
      episode = SimpleNamespace(enclosure="$(touch injected) episode", **dict.fromkeys(fields, ""))
      display.Config = {"execute_command": ""}
      display.Display.execute_command(None, episode)
      display.Config = {"execute_command": 'touch "{file}"'}
      display.Display.execute_command(None, episode)
      deadline = time.monotonic() + 30
      while not Path(episode.enclosure).exists() and time.monotonic() < deadline:
          time.sleep(0.1)
    PYTHON
    system libexec/"bin/python", "execute.py"
    assert_path_exists testpath/"$(touch injected) episode"
    refute_path_exists testpath/"injected"

    system libexec/"bin/python", "-c", <<~PYTHON
      import sys
      from castero.players.mpvplayer import MPVPlayer
      MPVPlayer.check_dependencies()
      import mpv

      if sys.platform == "darwin":
          # mpv_initialize also sets up the Touch Bar, which aborts because the test sandbox blocks the window server.
          handle = mpv.backend.mpv_create()
          assert handle
          mpv.backend.mpv_terminate_destroy(handle)
      else:
          mpv.MPV().terminate()
    PYTHON
  end
end
