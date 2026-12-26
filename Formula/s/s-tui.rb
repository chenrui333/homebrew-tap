class STui < Formula
  include Language::Python::Virtualenv

  desc "Stress testing and monitoring UI for CPUs"
  homepage "https://github.com/amanusk/s-tui"
  url "https://github.com/amanusk/s-tui/archive/refs/tags/v1.5.1.tar.gz"
  sha256 "d5400c6aff9ca5f5b600c8d3aac4bc8acc9af6312471b657026378e152d24127"
  license "GPL-2.0-or-later"
  head "https://github.com/amanusk/s-tui.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "34e04f16aede6999b37294a6a6f3755ae1e769369de322f6e8b8f879760962f7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "0e4d81deaa6e9dc927e288c022efd2c9379c47dd5be963e974ea140918f54c26"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c4e34aa4ba02f04044fd5daf1c030419d335054fd52c1b423345d954f22e7535"
    sha256 cellar: :any,                 arm64_linux:   "f25a8c4eaf56beb8473f23b08519db74db181c810d2fd82b746c37a65ca79dbc"
    sha256 cellar: :any,                 x86_64_linux:  "d32503b6be90e079eedc6c7d546b7cfcec5854a4e12ea5227c64c7fb3a6cec0f"
  end

  depends_on "python-setuptools" => :build
  depends_on "python@3.15"

  pypi_packages exclude_packages: "setuptools",
                extra_packages:   %w[flit-core packaging setuptools-scm vcs-versioning]

  resource "flit-core" do
    url "https://files.pythonhosted.org/packages/d3/8b/0370578a456986d6995344967a479dd5c9d4e064681550c2a9594bb58b4a/flit_core-4.2.0.tar.gz"
    sha256 "84e4e4d8fdd45ba2613800a3ebc6834de26d47ec9746efc3719f94181137b460"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "psutil" do
    url "https://files.pythonhosted.org/packages/aa/c6/d1ddf4abb55e93cebc4f2ed8b5d6dbad109ecb8d63748dd2b20ab5e57ebe/psutil-7.2.2.tar.gz"
    sha256 "0746f5f8d406af344fd547f1c8daa5f5c33dbc293bb8d6a16d80b4bb88f59372"
  end

  resource "setuptools-scm" do
    url "https://files.pythonhosted.org/packages/85/d8/fc143f88819ccf10ba2388ba86732ee2de193e578234e25a783f6cc14bf7/setuptools_scm-10.3.4.tar.gz"
    sha256 "a69f28bfc245608781205e912faae437c2b2165773afa4e7b979d77447a69dd2"
  end

  resource "urwid" do
    url "https://files.pythonhosted.org/packages/69/40/a376fd18490cab756a5454041aa0fd368bf347894b463ad0bf5fa4e000a8/urwid-5.4.0.tar.gz"
    sha256 "b42e347ce852b80ebb6b23b00187febd45857045557362e788f44853f8a99e47"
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
      flit-core packaging vcs-versioning setuptools-scm
    ]

    venv = virtualenv_create(libexec, "python3.15")
    build_resources.each do |name|
      venv.pip_install resource(name), build_isolation: false
    end
    venv.pip_install resources.reject { |r| build_resources.include?(r.name) }, build_isolation: false
    venv.pip_install_and_link buildpath, build_isolation: false
  end

  test do
    require "json"

    assert_match version.to_s, shell_output("#{bin}/s-tui --version")

    stats = JSON.parse(shell_output("#{bin}/s-tui --json"))
    assert_includes stats.keys, "Util"
    assert_includes 0.0..100.0, stats.dig("Util", "Avg").to_f
    assert_includes stats["Util"].keys, "Core 0"
  end
end
