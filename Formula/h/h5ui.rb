class H5ui < Formula
  include Language::Python::Virtualenv

  desc "TUI for inspecting HDF5 files"
  homepage "https://github.com/rhuygen/hdf5_ui"
  url "https://files.pythonhosted.org/packages/7c/fe/f875f8a47b4ce22b7d66ec82c39b870e6c1d522073e4d82bc5e809486918/h5ui-0.1.18.tar.gz"
  sha256 "ac3c7e446d164766a0e0e687cb3978d3a5d605e9ecc4641b8eae641b31e9e3de"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "87c3a8ea8f693b96b1af62cc55d529ca1b874fe260720b92ea3b6b0f10087b22"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b9316681d086ff2d68378c9185cdf80152fedce250ea516b212369109fd7a90d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2f41c71c010ced851a4abc1b516ad1977a9125ece56bcc7f4d63e21f7a9cc382"
    sha256 cellar: :any,                 arm64_linux:   "0ecfd6096497190ca2b347a70f382ef826969a35184227a3bc35504195176d7e"
    sha256 cellar: :any,                 x86_64_linux:  "d28bb43c9106f5243beece8be9bec5c74afd014c369b64e242ed4adcb124f82c"
  end

  depends_on "python-setuptools" => :build
  depends_on "hdf5"
  depends_on "numpy" => :no_linkage
  depends_on "pillow" => :no_linkage
  depends_on "python@3.14"

  pypi_packages exclude_packages: %w[numpy pillow setuptools],
                extra_packages:   %w[
                  calver cython flit-core hatch-fancy-pypi-readme hatch-vcs hatchling packaging pathspec
                  pkgconfig pluggy poetry-core python-sbom-backend setuptools-scm tomlkit trove-classifiers
                  vcs-versioning
                ]

  resource "calver" do
    url "https://files.pythonhosted.org/packages/4a/96/0c57e3e228ffc54074867406b659b197678674f1f0bf600d114965289834/calver-2025.10.20.tar.gz"
    sha256 "c98b376c2424642224d456b2f70c51402343e008c63d204634665e1a2a2835f5"
  end

  resource "cython" do
    url "https://files.pythonhosted.org/packages/98/de/dff7f5fcfd06a947b16bbd66568e3e8f291cd9a17c35fd04b43b5a7ad3bf/cython-3.3.2.tar.gz"
    sha256 "e789d9fd939b74fb8c572fc2b689e3b14bd141ba95243693a546064c8179a1d3"
  end

  resource "flit-core" do
    url "https://files.pythonhosted.org/packages/69/59/b6fc2188dfc7ea4f936cd12b49d707f66a1cb7a1d2c16172963534db741b/flit_core-3.12.0.tar.gz"
    sha256 "18f63100d6f94385c6ed57a72073443e1a71a4acb4339491615d0f16d6ff01b2"
  end

  resource "h5py" do
    url "https://files.pythonhosted.org/packages/db/33/acd0ce6863b6c0d7735007df01815403f5589a21ff8c2e1ee2587a38f548/h5py-3.16.0.tar.gz"
    sha256 "a0dbaad796840ccaa67a4c144a0d0c8080073c34c76d5a6941d6818678ef2738"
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

  resource "natsort" do
    url "https://files.pythonhosted.org/packages/e2/a9/a0c57aee75f77794adaf35322f8b6404cbd0f89ad45c87197a937764b7d0/natsort-8.4.0.tar.gz"
    sha256 "45312c4a0e5507593da193dedd04abb1469253b601ecaf63445ad80f0a1ea581"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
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

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/79/ed/5d12f19e8ad5e6a2ba0e1e10cdb1de6ee77a266065dc893645412aeb82bc/pygments-2.21.1.tar.gz"
    sha256 "53c6f74de0141a082ac434e208b3f467b4698804b75b40e5e1570f331b04243d"
  end

  resource "python-sbom-backend" do
    url "https://files.pythonhosted.org/packages/d7/6a/9751679fadb651ca4566fef14e5c7edad316ef885e6f5f5a089c4ffc5ba6/python_sbom_backend-0.1.2.tar.gz"
    sha256 "2c84213b403651550fe36053b90ef825346d20d69f93f56e835950b824bf13e4"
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

  resource "textual-fspicker" do
    url "https://files.pythonhosted.org/packages/dd/86/0c54609a006db9830d220285f77a353175ef6a105d6498e4b313f8b8ae59/textual_fspicker-1.1.0.tar.gz"
    sha256 "d881c0a825918631f33d22a2a571f67b4dc9fa02aed8df66c0c57374054f0d24"
  end

  resource "textual-imageview" do
    url "https://files.pythonhosted.org/packages/4b/31/3d8a517bd8694ee0d70fd260fbc20590f00a5fcde6ca1ce2edb174c000ac/textual_imageview-0.1.1.tar.gz"
    sha256 "4299d8ed677db0adb8fe945687470cf1421dcafd2a5dddab54b6ee8ef2ab3320"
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

  # Load the hex and image viewers on Python 3.12 and newer, and keep the image viewer from closing the app.
  patch do
    url "https://github.com/rhuygen/hdf5_ui/commit/830cc1e552be6a970e39b4e2c5933d1db622e547.patch?full_index=1"
    sha256 "d50efb638390e6602a9d24d803776194bfabaee1b6b9b7d3080b0c10a2975d85"
    type :unofficial
    resolves "https://github.com/rhuygen/hdf5_ui/pull/1"
  end

  deny_network_access!

  def install
    build_resources = %w[
      calver cython flit-core packaging pathspec poetry-core pkgconfig python-sbom-backend tomlkit
      trove-classifiers vcs-versioning setuptools-scm pluggy hatchling hatch-fancy-pypi-readme hatch-vcs
    ]

    # platformdirs only attaches an SBOM when python-sbom is available; skip that optional step.
    ENV["PYTHON_SBOM_DISABLE"] = "1"
    # Cython is only needed to build h5py.
    ENV["NO_CYTHON_COMPILE"] = "true"
    ENV["HDF5_DIR"] = formula_opt_prefix("hdf5")

    venv = virtualenv_create(libexec, "python3.14")
    # h5py runs cython from PATH.
    ENV.prepend_path "PATH", libexec/"bin"
    build_resources.each do |name|
      venv.pip_install resource(name), build_isolation: false
    end

    # Build pure-Python uv_build projects with hatchling instead of compiling uv.
    resource("textual-fspicker").stage do
      inreplace "pyproject.toml" do |s|
        s.gsub!(/uv_build[<>=][^"]*/, "hatchling")
        s.gsub! "uv_build", "hatchling.build"
      end
      venv.pip_install Pathname.pwd, build_isolation: false
    end

    installed = [*build_resources, "textual-fspicker"]
    venv.pip_install resources.reject { |r| installed.include?(r.name) }, build_isolation: false
    venv.pip_install_and_link buildpath, build_isolation: false
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    (testpath/"test.py").write <<~PYTHON
      import asyncio
      from importlib.metadata import version
      from pathlib import Path

      import h5py
      import numpy as np
      from h5tui.hdf5_tui import HDF5Browser, Views
      from textual.widgets import Tree

      assert version("h5ui") == "#{version}"

      with h5py.File("data.hdf5", "w") as f:
          f["numbers"] = np.array([10, 20, 30], dtype="int64")
          f["float"] = np.array([[0.5, np.nan], [2.5, np.inf]])
          f["long"] = np.array(range(50000), dtype="uint16").reshape(5000, 10)
          f["picture"] = np.zeros((4, 4), dtype="uint8")
          f["table"] = np.array([[1, 2], [3, 4]], dtype="int64")

      async def main():
          app = HDF5Browser()
          assert sorted(app.plugins) == ["hex-view", "image-view"]
          assert all(app.plugins.values())
          app.path = Path("data.hdf5").resolve()
          async with app.run_test() as pilot:
              await pilot.pause()
              tree = app.query_one(Tree)
              while not tree.root.children:
                  await pilot.pause(0.1)
              nodes = {str(node.label): node for node in tree.root.children}
              views = app.query_one(Views)
              info = app.query_one("#info-view")
              result = []
              shapes = {"numbers": "(3,)", "float": "(2, 2)", "long": "(5000, 10)", "picture": "(4, 4)", "table": "(2, 2)"}
              for name, shape in shapes.items():
                  label = f"D {name}"
                  tree.select_node(nodes[label])
                  while shape not in str(info.content):
                      await pilot.pause(0.1)
                  await app.workers.wait_for_complete()
                  await pilot.pause()
                  result.append((label, list(views.added_tabs)))
              return result

      print(asyncio.run(asyncio.wait_for(main(), 60)))
    PYTHON
    # Pillow has no image type for int64, so the integer table keeps the text view.
    expected = "[('D numbers', ['hex-view-tab']), ('D float', ['image-view-tab']), ('D long', ['image-view-tab']), " \
               "('D picture', ['image-view-tab']), ('D table', [])]"
    assert_equal expected, shell_output("#{libexec}/bin/python test.py").chomp

    assert_path_exists bin/"h5tui"
  end
end
