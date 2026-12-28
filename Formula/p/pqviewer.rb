class Pqviewer < Formula
  include Language::Python::Virtualenv

  desc "View Apache Parquet files in the terminal"
  homepage "https://github.com/thread53/pqviewer"
  url "https://files.pythonhosted.org/packages/5d/31/ef414527aabb2c61dcce4b4fc17ff0f3d428a6acca9e0124fd209c16a801/pqviewer-0.2.9.tar.gz"
  sha256 "202ed121451d276c053284f2618a127e7298e2707ad39e73de5837b3f3268ef9"
  license "MIT"
  revision 1
  head "https://github.com/thread53/pqviewer.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2db5d6447feeb7d5d1f32a8ae0db515d414106cb30baf2b30f65ffb8e4f3ea3c"
    sha256 cellar: :any, arm64_tahoe:   "10efe2c887a2e825bfd5ab6ea32c454fe0703d598bba2e4abcca53c2c9228026"
    sha256 cellar: :any, arm64_sequoia: "0d49c543913b267196eefcde0894bfa132fb46f323480a1c7a58de79d2c0f96e"
    sha256 cellar: :any, arm64_linux:   "ddd77a7c896a6b32e7eb4a33a3c312755a4044a9de367c02996457df69ab9312"
    sha256 cellar: :any, x86_64_linux:  "f14c8ec1c82eb0572a121b6cfa3be52a198d76cadf211c3bb541bb502134448e"
  end

  depends_on "cmake" => :build # for pyarrow
  depends_on "cython" => :build
  depends_on "ninja" => :build # for pyarrow
  depends_on "python-setuptools" => :build
  depends_on "rust" => :build # for libcst
  depends_on "apache-arrow"
  depends_on "libyaml"
  depends_on "numpy"
  depends_on "python@3.15"

  on_linux do
    depends_on "patchelf" => :build # for pyarrow
  end

  pypi_packages exclude_packages: %w[numpy setuptools],
                extra_packages:   %w[
                  calver flit-core hatch-vcs hatchling libcst packaging pathspec pluggy poetry-core
                  pyarrow==27.0.0 pyyaml scikit-build-core semantic-version setuptools-rust setuptools-scm
                  tomlkit trove-classifiers vcs-versioning
                ]

  resource "calver" do
    url "https://files.pythonhosted.org/packages/4a/96/0c57e3e228ffc54074867406b659b197678674f1f0bf600d114965289834/calver-2025.10.20.tar.gz"
    sha256 "c98b376c2424642224d456b2f70c51402343e008c63d204634665e1a2a2835f5"
  end

  resource "flit-core" do
    url "https://files.pythonhosted.org/packages/69/59/b6fc2188dfc7ea4f936cd12b49d707f66a1cb7a1d2c16172963534db741b/flit_core-3.12.0.tar.gz"
    sha256 "18f63100d6f94385c6ed57a72073443e1a71a4acb4339491615d0f16d6ff01b2"
  end

  resource "hatch-vcs" do
    url "https://files.pythonhosted.org/packages/6b/b0/4cc743d38adbee9d57d786fa496ed1daadb17e48589b6da8fa55717a0746/hatch_vcs-0.5.0.tar.gz"
    sha256 "0395fa126940340215090c344a2bf4e2a77bcbe7daab16f41b37b98c95809ff9"
  end

  resource "hatchling" do
    url "https://files.pythonhosted.org/packages/7a/f1/e47b937226ae3b093bbd0132eb0b7ee5bfad12c2b5324afd10ae49946b05/hatchling-1.33.0.tar.gz"
    sha256 "4c422bd4d554fcff5de5b73e9596f85e41e9f97f7e553d8f7595ecb31a627bef"
  end

  resource "libcst" do
    url "https://files.pythonhosted.org/packages/92/55/db3877a95029ab2e76c92d9f8b392090270e3eaab904b638804e8cb889b7/libcst-1.10.0.tar.gz"
    sha256 "3d0a2a2aaee4eb5f70eba9339284a67cc48d1fc7d680a081c2b5075472a58222"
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

  resource "pluggy" do
    url "https://files.pythonhosted.org/packages/bf/db/7fc19e6f2dc92a966727031389fc2e08b558f0f25eb7403c1119ad4713cd/pluggy-1.7.0.tar.gz"
    sha256 "d1eaa46ebb595891b860ab086b4d09c8588af65ebd4361b8e8f4bb8920b90ba8"
  end

  resource "poetry-core" do
    url "https://files.pythonhosted.org/packages/42/b5/50f1fda26c4fe5b1d6ce5cdf0391bdfa1ca12fdcb8ad68344d5cf678fc90/poetry_core-2.5.0.tar.gz"
    sha256 "81d04c9253b19d0604718268d781867c8f7b2128e5b25bbf1e84141eec6b89c4"
  end

  resource "pyarrow" do
    url "https://files.pythonhosted.org/packages/11/9a/a023d0eb0160adc7f84df95a81fc262a22dd59e07baaa2aa5e295dfd158b/pyarrow-27.0.0.tar.gz"
    sha256 "5566bb16fb1806a440641c263b24cbd1c64fcda29f5f0d4ee625aee3201c27e1"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/79/ed/5d12f19e8ad5e6a2ba0e1e10cdb1de6ee77a266065dc893645412aeb82bc/pygments-2.21.1.tar.gz"
    sha256 "53c6f74de0141a082ac434e208b3f467b4698804b75b40e5e1570f331b04243d"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
    sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
  end

  resource "rich" do
    url "https://files.pythonhosted.org/packages/c0/8f/0722ca900cc807c13a6a0c696dacf35430f72e0ec571c4275d2371fca3e9/rich-15.0.0.tar.gz"
    sha256 "edd07a4824c6b40189fb7ac9bc4c52536e9780fbbfbddf6f1e2502c31b068c36"
  end

  resource "scikit-build-core" do
    url "https://files.pythonhosted.org/packages/04/59/276828dd7f3628a4df0080838e8f4090c28ae1afaa631a631db525271a19/scikit_build_core-1.2.1.tar.gz"
    sha256 "551b512ec95dcaf83d9b7cbdbf75f3c48a32f957a0c276a278acbe026c1639d3"
  end

  resource "semantic-version" do
    url "https://files.pythonhosted.org/packages/7d/31/f2289ce78b9b473d582568c234e104d2a342fd658cc288a7553d83bb8595/semantic_version-2.10.0.tar.gz"
    sha256 "bdabb6d336998cbb378d4b9db3a4b56a1e3235701dc05ea2690d9a997ed5041c"
  end

  resource "setuptools-rust" do
    url "https://files.pythonhosted.org/packages/e0/16/250584d5e4838b75d6475a07a89bacb2f36272d97314f68fd1e895d38831/setuptools_rust-1.14.0.tar.gz"
    sha256 "506bcfa4431dfdc864b669e254c5573e309adce30802b2c41a736804d0450135"
  end

  resource "setuptools-scm" do
    url "https://files.pythonhosted.org/packages/85/d8/fc143f88819ccf10ba2388ba86732ee2de193e578234e25a783f6cc14bf7/setuptools_scm-10.3.4.tar.gz"
    sha256 "a69f28bfc245608781205e912faae437c2b2165773afa4e7b979d77447a69dd2"
  end

  resource "textual" do
    url "https://files.pythonhosted.org/packages/74/81/deb64257783485f58c5233fc4363d6ab1d6a1b249b5491bf45a366801255/textual-0.46.0.tar.gz"
    sha256 "66d30f07d082ee5083ea898103e70b8720a98658e0bd3153fbb934a437ffe6f5"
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

  deny_network_access!

  def fetch
    # setuptools-rust runs offline, so fetch the crates that libcst needs for all targets.
    resource("libcst").stage { cd("native") { system "cargo", "fetch", "--locked" } }
  end

  def install
    build_resources = %w[
      calver flit-core packaging pathspec poetry-core pyyaml semantic-version tomlkit trove-classifiers
      vcs-versioning setuptools-scm pluggy hatchling hatch-vcs scikit-build-core setuptools-rust libcst
    ]

    ENV.append_path "PYTHONPATH", formula_opt_libexec("cython")/Language::Python.site_packages("python3.15")

    ENV["CARGO_NET_OFFLINE"] = "true"

    venv = virtualenv_create(libexec, "python3.15")
    build_resources.each do |name|
      venv.pip_install resource(name), build_isolation: false
    end
    venv.pip_install resources.reject { |r| build_resources.include?(r.name) }, build_isolation: false
    venv.pip_install_and_link buildpath, build_isolation: false
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    assert_match "The specified path does not exist.", shell_output("#{bin}/pqviewer missing.parquet")
    (testpath/"bad.parquet").write "junk"
    assert_match "Could not open Parquet input source", shell_output("#{bin}/pqviewer bad.parquet")

    (testpath/"view.py").write <<~PYTHON
      import asyncio
      import pyarrow as pa
      import pyarrow.parquet as pq
      from pqviewer.app import PQViewer
      from pqviewer.core.file_parser import FileParser

      pq.write_table(pa.table({"name": ["brew", "tap"], "stars": [1, 2]}), "test.parquet")
      parsed = FileParser("test.parquet")
      print(parsed.schema())

      async def main():
          app = PQViewer(parsed)
          async with app.run_test() as pilot:
              await pilot.pause()
              print(app.query_one("#datatable_content").border_subtitle)

      asyncio.run(main())
    PYTHON
    output = shell_output("#{libexec}/bin/python view.py")
    assert_equal "[('name', 'string'), ('stars', 'int64')]\nTotal rows: 2\n", output
  end
end
