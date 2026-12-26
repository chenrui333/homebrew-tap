class Nvitop < Formula
  include Language::Python::Virtualenv

  desc "Interactive NVIDIA GPU process viewer and resource monitor"
  homepage "https://nvitop.readthedocs.io/"
  url "https://github.com/XuehaiPan/nvitop/archive/refs/tags/v1.7.2.tar.gz"
  sha256 "1c56bdb0c61bf815046a66ab56166f9cfb4754dc8e8bf37ec9ae9a55ac77d8f8"
  license all_of: ["Apache-2.0", "GPL-3.0-only"]
  head "https://github.com/XuehaiPan/nvitop.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "58aab0daec09a57f40a281b836eff00d68b04e40f2d6f15747b87612abd984ca"
    sha256 cellar: :any, arm64_linux:  "b446408aaa7d86282eb6f9eb1e3dcc9476b0fcc0597e6ab7d9cd6b7594fa9dbd"
    sha256 cellar: :any, x86_64_linux: "b75083725d7737ad7a0e627e7d42f070164c1bc4480c36c492ea27ca1bd790c2"
  end

  depends_on "python-setuptools" => :build
  depends_on :linux
  depends_on "python@3.15"

  pypi_packages exclude_packages: "setuptools"

  resource "nvidia-ml-py" do
    url "https://files.pythonhosted.org/packages/fd/30/b25216758be3d3e2834825d8193609e2d71c770a8bd7984438c058c90268/nvidia_ml_py-13.615.71.tar.gz"
    sha256 "bebe4e48f51b1dc75028c0815cb7bfa14a31a5bb80be70c9d980c6036953fc3d"
  end

  resource "psutil" do
    url "https://files.pythonhosted.org/packages/aa/c6/d1ddf4abb55e93cebc4f2ed8b5d6dbad109ecb8d63748dd2b20ab5e57ebe/psutil-7.2.2.tar.gz"
    sha256 "0746f5f8d406af344fd547f1c8daa5f5c33dbc293bb8d6a16d80b4bb88f59372"
  end

  deny_network_access!

  def install
    venv = virtualenv_create(libexec, "python3.15")
    venv.pip_install resources, build_isolation: false
    venv.pip_install_and_link buildpath, build_isolation: false
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nvitop --version")

    # Interval validation runs before NVML probes the host's GPUs.
    output = shell_output("#{bin}/nvitop --interval 0.1 2>&1", 2)
    assert_match "the interval 0.1s is too short", output
    assert_match "Expected 1/4 or higher.", output
    refute_match "Traceback", output

    (testpath/"host.py").write <<~PYTHON
      import os
      from nvitop import HostProcess, bytes2human, human2bytes

      assert human2bytes("1.5GiB") == 1610612736
      assert bytes2human(2048) == "2KiB"
      assert "host.py" in HostProcess(os.getpid()).command()
    PYTHON
    system libexec/"bin/python", "host.py"
  end
end
