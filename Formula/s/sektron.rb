class Sektron < Formula
  desc "MIDI step sequencer for live performance in the terminal"
  homepage "https://github.com/emprcl/sektron"
  url "https://github.com/emprcl/sektron/archive/refs/tags/v0.2.1.tar.gz"
  sha256 "f224a0327bf1f7807d986e17a56a0e69f0a61f9ce55a9d45441b7783bd35d6cc"
  license "MIT"
  head "https://github.com/emprcl/sektron.git", branch: "main"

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
