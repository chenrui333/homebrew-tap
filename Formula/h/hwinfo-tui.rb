class HwinfoTui < Formula
  include Language::Python::Virtualenv

  desc "Plot sensor data from HWiNFO CSV logs in the terminal"
  homepage "https://github.com/JuanjoFuchs/hwinfo-tui"
  url "https://github.com/JuanjoFuchs/hwinfo-tui/archive/refs/tags/v1.1.2.tar.gz"
  sha256 "9df63f2954b65c73cab45b3db81b3ad495e4ab078ea9f08382c776e87b05ba79"
  license "MIT"
  head "https://github.com/JuanjoFuchs/hwinfo-tui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "5f5b06d8ef355a6d9d4758d98cbab1530ef17c2a67cad2ed61621d72ca6e8c99"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "9a6e6059737d72c92a55575a78c2420d8d665a20c4c4d1e4c77339b24ad09b6a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9d40f7999a7391ad04ee96b55233d7e451f8e3a7e44d351420b4e5e6fbdef9ef"
    sha256 cellar: :any,                 arm64_linux:   "485164a905183383a58b4f8d7d328db24367def8dee02aa43785acac2dea1f85"
    sha256 cellar: :any,                 x86_64_linux:  "57d101c695354343cf37ba522df8084b00c356a953f75db1684e236ba149e11f"
  end

  depends_on "cython" => :build
  depends_on "ninja" => :build
  depends_on "python-setuptools" => :build
  depends_on "numpy" => :no_linkage
  depends_on "pydantic" => :no_linkage
  depends_on "python@3.15"

  pypi_packages exclude_packages: %w[numpy pydantic setuptools],
                extra_packages:   %w[
                  calver flit-core hatch-fancy-pypi-readme hatch-vcs hatchling meson==1.13.0 meson-python
                  packaging pathspec pdm-backend pluggy poetry-core pyproject-metadata setuptools-scm tomlkit
                  trove-classifiers vcs-versioning versioneer
                ]

  resource "annotated-doc" do
    url "https://files.pythonhosted.org/packages/0b/7d/bdbf3062e5dae31da8b3de1e3269110beb93d268df4a7f6d22b167c6cee0/annotated_doc-0.0.7.tar.gz"
    sha256 "0a30ef8f5322a4173720ae6712dc9a5e58f5a19868f3f167b4b5778db066c2b5"
  end

  resource "calver" do
    url "https://files.pythonhosted.org/packages/4a/96/0c57e3e228ffc54074867406b659b197678674f1f0bf600d114965289834/calver-2025.10.20.tar.gz"
    sha256 "c98b376c2424642224d456b2f70c51402343e008c63d204634665e1a2a2835f5"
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

  resource "markdown-it-py" do
    url "https://files.pythonhosted.org/packages/d6/42/7307c420a8571c10f5a10ecc9f5cccbb433093f4ba69e03f32efb09e05e6/markdown_it_py-4.4.0.tar.gz"
    sha256 "fd3818d620986c906b06e15cd8d2013a55fe58c948ce1fe6f2ebf926145a0503"
  end

  resource "mdurl" do
    url "https://files.pythonhosted.org/packages/d6/54/cfe61301667036ec958cb99bd3efefba235e65cdeb9c84d24a8293ba1d90/mdurl-0.1.2.tar.gz"
    sha256 "bb413d29f5eea38f31dd4754dd7377d4465116fb207585f97bf925588687c1ba"
  end

  resource "meson" do
    url "https://files.pythonhosted.org/packages/03/4f/0791ef3439e8fb4c23bd300c877ee5f44609b8e5f27013aab25c78293e34/meson-1.13.0.tar.gz"
    sha256 "9c689a80a73bd51d98868f463f3554a64e4def838a609c2bfd223f048b0c2d02"
  end

  resource "meson-python" do
    url "https://files.pythonhosted.org/packages/b4/40/343ae23722d5d66a7b94b752d1b194202640995296379333b274b1860871/meson_python-0.22.1.tar.gz"
    sha256 "52c88628b0e5671592dc2306613fb5f6f3615fd24def059b9894f143b7f9a139"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "pandas" do
    url "https://files.pythonhosted.org/packages/8e/1c/c72c50f6da0283a55096f004c67ecf8f4523eae4dc97fe2b124332ba58f6/pandas-3.1.2.tar.gz"
    sha256 "66c6613dbc2b5e47c1e716d8b74e78849e19ec8ef61b60d4752e725bf61e758b"
  end

  resource "pathspec" do
    url "https://files.pythonhosted.org/packages/5a/82/42f767fc1c1143d6fd36efb827202a2d997a375e160a71eb2888a925aac1/pathspec-1.1.1.tar.gz"
    sha256 "17db5ecd524104a120e173814c90367a96a98d07c45b2e10c2f3919fff91bf5a"
  end

  resource "pdm-backend" do
    url "https://files.pythonhosted.org/packages/fc/d5/a82f533ed51f91a2183faf67a1fcb3b759615ffeca95d05b3e7648bf84bf/pdm_backend-2.5.0.tar.gz"
    sha256 "7953b994563d3151755e3364b9d0cfe817ed0eaecdf27c8f777f412d26bcd98a"
  end

  resource "plotext" do
    url "https://files.pythonhosted.org/packages/c9/d7/f75f397af966fe252d0d34ffd3cae765317fce2134f925f95e7d6725d1ce/plotext-5.3.2.tar.gz"
    sha256 "52d1e932e67c177bf357a3f0fe6ce14d1a96f7f7d5679d7b455b929df517068e"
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

  resource "pyproject-metadata" do
    url "https://files.pythonhosted.org/packages/4f/76/1cae539918a7b1746d624c2f01560b793c22cd8c081157505bb9bbf0e34d/pyproject_metadata-0.12.1.tar.gz"
    sha256 "8809a4df6fe08279b39a8890669506ed3158e0617855ac9aff098fcbe772ae4c"
  end

  resource "python-dateutil" do
    url "https://files.pythonhosted.org/packages/18/39/b3927f3616f6223832f9b760e4208e8a7c7e1dea2b4d9ad7d32a5d214c3a/python_dateutil-4.0.0.tar.gz"
    sha256 "d7295ff14fdc0f92f662100bfb6c551d160ca090f2939f1ec5b9794265c03f06"
  end

  resource "rich" do
    url "https://files.pythonhosted.org/packages/c0/8f/0722ca900cc807c13a6a0c696dacf35430f72e0ec571c4275d2371fca3e9/rich-15.0.0.tar.gz"
    sha256 "edd07a4824c6b40189fb7ac9bc4c52536e9780fbbfbddf6f1e2502c31b068c36"
  end

  resource "setuptools-scm" do
    url "https://files.pythonhosted.org/packages/85/d8/fc143f88819ccf10ba2388ba86732ee2de193e578234e25a783f6cc14bf7/setuptools_scm-10.3.4.tar.gz"
    sha256 "a69f28bfc245608781205e912faae437c2b2165773afa4e7b979d77447a69dd2"
  end

  resource "shellingham" do
    url "https://files.pythonhosted.org/packages/58/15/8b3609fd3830ef7b27b655beb4b4e9c62313a4e8da8c676e142cc210d58e/shellingham-1.5.4.tar.gz"
    sha256 "8dbca0739d487e5bd35ab3ca4b36e11c4078f3a234bfce294b0a0291363404de"
  end

  resource "toml" do
    url "https://files.pythonhosted.org/packages/be/ba/1f744cdc819428fc6b5084ec34d9b30660f6f9daaf70eead706e3203ec3c/toml-0.10.2.tar.gz"
    sha256 "b3bda1d108d5dd99f4a20d24d9c348e91c4db7ab1b749200bded2f839ccbe68f"
  end

  resource "tomlkit" do
    url "https://files.pythonhosted.org/packages/c9/85/4a7c68111c057a6498f5bc721ef93b388b420bb31d7020759f18a5f0c2ec/tomlkit-0.15.3.tar.gz"
    sha256 "b3c3020ec1a4bd469d12e31fb4da938e7f6ba758cdbec3fd9047db63120eaf81"
  end

  resource "trove-classifiers" do
    url "https://files.pythonhosted.org/packages/bf/93/af436dfaa845cab5d96f0adbc1e4f3730532d37fa249e4eb796fb1d7fc82/trove_classifiers-2026.9.21.13.tar.gz"
    sha256 "0a9ebc8d4e2f3e8a22848c5258033035bec17a3012ac3fea16dbaa764489eb71"
  end

  resource "typer" do
    url "https://files.pythonhosted.org/packages/a8/84/3551659d0d3d54c329b8ac35754c17e4e1270f59910c2c1e5a13f7366d29/typer-0.29.5.tar.gz"
    sha256 "10a9806f2b03a5579ab2ebce39c5daba9c268b61b1a3e485db040ea0e1342e68"
  end

  resource "tzdata" do
    url "https://files.pythonhosted.org/packages/7a/29/6a1391d31cd00ff9e927215a224a880e1e84e826b64ba80a499e51c074d8/tzdata-2026.6.tar.gz"
    sha256 "85d2cd9c09f81f0bb29db27759fc83af4f1e620efb814f8c5bf8b4cc4feece6d"
  end

  resource "vcs-versioning" do
    url "https://files.pythonhosted.org/packages/ad/e7/2a691db7d076b75d099fdba1a14cd966931f2aeb591e77f6d22f15097326/vcs_versioning-2.6.0.tar.gz"
    sha256 "22e9159288e2d8bca2fa6f6c31c34c9c66aec157f60e9e526f5d160d2516d60f"
  end

  resource "versioneer" do
    url "https://files.pythonhosted.org/packages/72/74/a699f62f1d63d47e375987205bd63f02524b06447337d7443ff9cbeeff5e/versioneer-0.30.tar.gz"
    sha256 "697506f246140c80859e5ea4b1433fd80eff649a806e7cfc853f64fb3fc056a8"
  end

  resource "watchdog" do
    url "https://files.pythonhosted.org/packages/33/d3/38e18c9559b96fca53df98979e72cafcd498aba41b57f0830fc31008ffc2/watchdog-7.1.1.tar.gz"
    sha256 "d7dc3bf0c3417c002ee976e958479c54d8ca18cbb3532fadbe69511fa389da15"
  end

  deny_network_access!

  def install
    build_resources = %w[
      calver flit-core meson packaging pathspec pdm-backend poetry-core pyproject-metadata meson-python tomlkit
      trove-classifiers vcs-versioning setuptools-scm pluggy hatchling hatch-fancy-pypi-readme hatch-vcs
      versioneer
    ]

    ENV.append_path "PYTHONPATH", formula_opt_libexec("cython")/Language::Python.site_packages("python3.15")
    # pandas needs the virtualenv's meson and Python, which can import versioneer.
    ENV.prepend_path "PATH", libexec/"bin"

    venv = virtualenv_create(libexec, "python3.15")
    build_resources.each do |name|
      venv.pip_install resource(name), build_isolation: false
    end
    venv.pip_install resources.reject { |r| build_resources.include?(r.name) }, build_isolation: false
    venv.pip_install_and_link buildpath, build_isolation: false

    generate_completions_from_executable(bin/"hwinfo-tui", shell_parameter_format: :typer)
  end

  def caveats
    <<~EOS
      hwinfo-tui reads CSV logs. HWiNFO itself only runs on Windows, so record the
      log there and copy or share the file with this machine.
    EOS
  end

  test do
    ENV["NO_COLOR"] = "1"

    assert_match version.to_s, shell_output("#{bin}/hwinfo-tui --version")

    (testpath/"sensors.csv").write <<~CSV
      Date,Time,CPU Package Power [W],Total CPU Usage [%]
      24.12.2026,10:00:00.000,35.5,12.0
      24.12.2026,10:00:01.000,41.5,18.0
    CSV
    output = shell_output("#{bin}/hwinfo-tui list-sensors sensors.csv --unit %")
    assert_match "Total CPU Usage", output
    refute_match "CPU Package Power", output

    (testpath/"read.py").write <<~PYTHON
      from pathlib import Path
      from hwinfo_tui.data.csv_reader import CSVReader

      reader = CSVReader(Path("sensors.csv"))
      sensors = reader.initialize_sensors(reader.find_matching_sensors(["package power"]))
      reader.read_initial_data()
      print({name: sensor.values for name, sensor in sensors.items()})
    PYTHON
    assert_equal "{'CPU Package Power [W]': [35.5, 41.5]}", shell_output("#{libexec}/bin/python read.py").chomp
  end
end
