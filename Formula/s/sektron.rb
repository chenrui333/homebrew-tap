class Sektron < Formula
  desc "MIDI step sequencer for live performance in the terminal"
  homepage "https://github.com/emprcl/sektron"
  url "https://github.com/emprcl/sektron/archive/refs/tags/v0.2.1.tar.gz"
  sha256 "f224a0327bf1f7807d986e17a56a0e69f0a61f9ce55a9d45441b7783bd35d6cc"
  license "MIT"
  head "https://github.com/emprcl/sektron.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2af2d3c0b8256e8253bf76cf41e615f0964b2fb54892cd5df5bdddb55ee6c835"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "9911eb10dad9a0f4e40c44ebe39fd61d8ad4b660678b05515a6d2cac0185c961"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "79941c594b84db68c9d9a05d394f3015f87d6b24a18ab48635d713c9b9634337"
    sha256 cellar: :any,                 arm64_linux:   "8eb3ee471d8d50d391e676f1a5b4b7aa60db24f43556bd5981fab5dbb685b5a4"
    sha256 cellar: :any,                 x86_64_linux:  "2daf936b24a93ac8b325439c1cd175a514b07e381055766f4a67976522e88748"
  end

  depends_on "go" => :build

  on_linux do
    depends_on "alsa-lib"
  end

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    # Upstream writes the version into this embedded file in its release workflow.
    (buildpath/"VERSION").atomic_write "#{version}\n"

    system "go", "build", *std_go_args
  end

  test do
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/sektron --version")

    output = shell_output("#{bin}/sektron --keyboard azerty --patterns 2>&1", 2)
    assert_match "flag needs an argument: -patterns", output
    refute_match "panic", output

    if OS.linux?
      # An empty ALSA configuration hides the default sequencer even on hosts with MIDI devices.
      log = testpath/"sektron.log"
      with_test_process("env", "ALSA_CONFIG_PATH=/dev/null", bin/"sektron", "--config", "config.json",
                        "--patterns", "patterns.json", in: File::NULL, [:out, :err] => log.to_s) do |pid|
        _, status = Timeout.timeout(10) { Process.wait2(pid) }
        assert_equal 1, status.exitstatus
      end
      # RtMidi's error text can contain invalid UTF-8.
      output = log.binread
      assert_match "no midi drivers", output
      refute_match "panic", output
    end
  end
end
