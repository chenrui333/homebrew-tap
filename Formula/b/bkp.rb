class Bkp < Formula
  include Language::Python::Virtualenv

  desc "Command-line utility that backs up files and directories"
  homepage "https://github.com/gergelyk/bkp"
  url "https://github.com/gergelyk/bkp/archive/refs/tags/1.0.0.tar.gz"
  sha256 "45336b17b20eec7c95b5d383d31063fa107845ee5152692e024a4d53a98ccc24"
  license "MIT"
  head "https://github.com/gergelyk/bkp.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "af9cd2e85226ac027683deabeb574fc89a6019f994cff2a726674b8c761b8b6e"
    sha256 cellar: :any_skip_relocation, all: "d6ce930261283abd10a09a0e51d303319555a97edb0e22f674ad10d866a0cb34"
  end

  # Python 3.14 and newer extract archives with a filter that misplaces absolute paths.
  # TODO: Use the latest Python once bkp passes an explicit filter to `tar.extract` in bkp/tarop.py.
  depends_on "python@3.13"

  # click 8.3 and newer report unset options as given, which makes `--restore` and `--info` fail.
  # TODO: Drop the click pin once `check_invalid_options` in bkp/__init__.py handles unset defaults.
  pypi_packages extra_packages: %w[click==8.1.8 flit-core poetry-core]

  resource "click" do
    url "https://files.pythonhosted.org/packages/b9/2e/0090cbf739cee7d23781ad4b89a9894a41538e4fcf4c31dcdd705b78eb8b/click-8.1.8.tar.gz"
    sha256 "ed53c9d8990d83c2a27deae68e4ee337473f6330c040a31d4225c9574d16096a"
  end

  resource "flit-core" do
    url "https://files.pythonhosted.org/packages/69/59/b6fc2188dfc7ea4f936cd12b49d707f66a1cb7a1d2c16172963534db741b/flit_core-3.12.0.tar.gz"
    sha256 "18f63100d6f94385c6ed57a72073443e1a71a4acb4339491615d0f16d6ff01b2"
  end

  resource "poetry-core" do
    url "https://files.pythonhosted.org/packages/42/b5/50f1fda26c4fe5b1d6ce5cdf0391bdfa1ca12fdcb8ad68344d5cf678fc90/poetry_core-2.5.0.tar.gz"
    sha256 "81d04c9253b19d0604718268d781867c8f7b2128e5b25bbf1e84141eec6b89c4"
  end

  deny_network_access!

  def install
    build_resources = %w[
      flit-core poetry-core
    ]

    venv = virtualenv_create(libexec, "python3.13")
    build_resources.each do |name|
      venv.pip_install resource(name), build_isolation: false
    end
    venv.pip_install resources.reject { |r| build_resources.include?(r.name) }, build_isolation: false
    venv.pip_install_and_link buildpath, build_isolation: false

    generate_completions_from_executable(bin/"bkp", shell_parameter_format: :click)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bkp --version")

    note = testpath/"note.txt"
    note.write "first"
    assert_match "Created: #{note}.b01", shell_output("#{bin}/bkp --archive --message homebrew #{note}")
    assert_match "homebrew", shell_output("#{bin}/bkp --info #{note}.b01")

    note.atomic_write "second"
    assert_match "Restored: #{note}", shell_output("#{bin}/bkp --restore --yes #{note}.b01")
    assert_equal "first", note.read
  end
end
