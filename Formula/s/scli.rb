class Scli < Formula
  include Language::Python::Shebang
  include Language::Python::Virtualenv

  desc "Terminal user interface for the Signal messenger"
  homepage "https://github.com/isamert/scli"
  license "GPL-3.0-only"
  head "https://github.com/isamert/scli.git", branch: "master"

  stable do
    url "https://github.com/isamert/scli/archive/refs/tags/v0.7.5.tar.gz"
    sha256 "5a470502bfaebb18633b4a3c48121970bcb570ab982b07e1081949f6e8de36dd"

    # Do not require resource limits that macOS lacks.
    patch do
      url "https://github.com/isamert/scli/commit/f2775643ea7c90210c066f0a0fb8a30f62b4f343.patch?full_index=1"
      sha256 "20e07535e606eaccb1e82e64fb96304a47afc5c647abecdc03c9ee3366f8434b"
      type :backport
      resolves "https://github.com/isamert/scli/pull/229"
    end
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "bf563fd3b6ea278e6f6350a74dab82ea7866a4d44433453f6d73128bc4d67fdb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a0163ce2a60d27f9ba967c9bc9fa574fb0ecadaf17b5f05984fa266014eac0f0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b192ae6c49d2833d9d82a230a3e5496e1f9a75456d1d5078888574753ae68a1b"
    sha256 cellar: :any,                 arm64_linux:   "a51839dded23b809402c68794b9f4e42e7f8f72b7821f882c8a96e393a5d2099"
    sha256 cellar: :any,                 x86_64_linux:  "088b48bb4b52204fe76b7b5ed1e050888a91dfea2c9b8b5e1c8fc437807b26d2"
  end

  depends_on "python-setuptools" => :build
  depends_on "dbus"
  depends_on "python@3.15"
  depends_on "signal-cli"

  pypi_packages package_name:     "",
                extra_packages:   %w[
                  calver flit-core hatchling packaging pathspec pluggy poetry-core pyqrcode
                  setuptools-scm tomlkit trove-classifiers urwid urwid-readline
                  vcs-versioning
                ],
                exclude_packages: "setuptools"

  resource "calver" do
    url "https://files.pythonhosted.org/packages/4a/96/0c57e3e228ffc54074867406b659b197678674f1f0bf600d114965289834/calver-2025.10.20.tar.gz"
    sha256 "c98b376c2424642224d456b2f70c51402343e008c63d204634665e1a2a2835f5"
  end

  resource "flit-core" do
    url "https://files.pythonhosted.org/packages/d3/8b/0370578a456986d6995344967a479dd5c9d4e064681550c2a9594bb58b4a/flit_core-4.2.0.tar.gz"
    sha256 "84e4e4d8fdd45ba2613800a3ebc6834de26d47ec9746efc3719f94181137b460"
  end

  resource "hatchling" do
    url "https://files.pythonhosted.org/packages/7a/f1/e47b937226ae3b093bbd0132eb0b7ee5bfad12c2b5324afd10ae49946b05/hatchling-1.33.0.tar.gz"
    sha256 "4c422bd4d554fcff5de5b73e9596f85e41e9f97f7e553d8f7595ecb31a627bef"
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

  resource "pyqrcode" do
    url "https://files.pythonhosted.org/packages/37/61/f07226075c347897937d4086ef8e55f0a62ae535e28069884ac68d979316/PyQRCode-1.2.1.tar.gz"
    sha256 "fdbf7634733e56b72e27f9bce46e4550b75a3a2c420414035cae9d9d26b234d5"
  end

  resource "setuptools-scm" do
    url "https://files.pythonhosted.org/packages/85/d8/fc143f88819ccf10ba2388ba86732ee2de193e578234e25a783f6cc14bf7/setuptools_scm-10.3.4.tar.gz"
    sha256 "a69f28bfc245608781205e912faae437c2b2165773afa4e7b979d77447a69dd2"
  end

  resource "tomlkit" do
    url "https://files.pythonhosted.org/packages/c9/85/4a7c68111c057a6498f5bc721ef93b388b420bb31d7020759f18a5f0c2ec/tomlkit-0.15.3.tar.gz"
    sha256 "b3c3020ec1a4bd469d12e31fb4da938e7f6ba758cdbec3fd9047db63120eaf81"
  end

  resource "trove-classifiers" do
    url "https://files.pythonhosted.org/packages/bf/93/af436dfaa845cab5d96f0adbc1e4f3730532d37fa249e4eb796fb1d7fc82/trove_classifiers-2026.9.21.13.tar.gz"
    sha256 "0a9ebc8d4e2f3e8a22848c5258033035bec17a3012ac3fea16dbaa764489eb71"
  end

  resource "urwid" do
    url "https://files.pythonhosted.org/packages/69/40/a376fd18490cab756a5454041aa0fd368bf347894b463ad0bf5fa4e000a8/urwid-5.4.0.tar.gz"
    sha256 "b42e347ce852b80ebb6b23b00187febd45857045557362e788f44853f8a99e47"
  end

  resource "urwid-readline" do
    url "https://files.pythonhosted.org/packages/aa/7c/ce5328856a738130a94779a935c93e3b253265b59d9ffc61160d69b8c84f/urwid_readline-0.17.0.tar.gz"
    sha256 "ea506acd4a23d7c0e91f7313e9f8c8e15efc75a300edec1e7b3c31db895aca04"
  end

  resource "vcs-versioning" do
    url "https://files.pythonhosted.org/packages/ad/e7/2a691db7d076b75d099fdba1a14cd966931f2aeb591e77f6d22f15097326/vcs_versioning-2.6.0.tar.gz"
    sha256 "22e9159288e2d8bca2fa6f6c31c34c9c66aec157f60e9e526f5d160d2516d60f"
  end

  resource "wcwidth" do
    url "https://files.pythonhosted.org/packages/26/a7/47de4acf6d05145685a9c8ac9de666af935a1cf491197e8add76d4c4f21d/wcwidth-0.9.6.tar.gz"
    sha256 "17ed780897b9dcc95eb71324425b2bc0500a6f4d4f2461db6ac4fd212daa3f3c"
  end

  deny_network_access!

  def install
    build_resources = %w[
      calver flit-core packaging pathspec poetry-core tomlkit trove-classifiers vcs-versioning setuptools-scm
      pluggy hatchling
    ]

    venv = virtualenv_create(libexec, "python3.15")
    build_resources.each do |name|
      venv.pip_install resource(name), build_isolation: false
    end

    # Build urwid-readline with hatchling instead of compiling uv.
    resource("urwid-readline").stage do
      inreplace "pyproject.toml" do |s|
        s.gsub!(/uv_build[<>=][^"]*/, "hatchling")
        s.gsub! "uv_build", "hatchling.build"
      end
      venv.pip_install Pathname.pwd, build_isolation: false
    end
    installed = build_resources + ["urwid-readline"]
    venv.pip_install resources.reject { |r| installed.include?(r.name) }, build_isolation: false

    # scli reads its version from a file next to the script.
    (libexec/"app").install "scli", "VERSION"
    rewrite_shebang python_shebang_rewrite_info(venv.root/"bin/python"), libexec/"app/scli"
    bin.install_symlink libexec/"app/scli"
  end

  test do
    ENV["XDG_DATA_HOME"] = (testpath/"data").to_s

    assert_match version.to_s, shell_output("#{bin}/scli --version")
    assert_match "Could not find any registered accounts", shell_output("#{bin}/scli 2>&1", 1)

    (testpath/"data/signal-cli/data/accounts.json").write <<~JSON
      {"accounts": [{"number": "+15550100001", "path": "1"}, {"number": "+15550100002", "path": "2"}]}
    JSON
    output = shell_output("#{bin}/scli 2>&1", 1)
    assert_match "Multiple accounts found", output
    assert_match "scli --username=+15550100002", output
  end
end
