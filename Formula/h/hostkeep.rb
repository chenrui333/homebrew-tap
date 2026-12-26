class Hostkeep < Formula
  desc "Terminal UI and command-line editor for /etc/hosts"
  homepage "https://github.com/volodymyr-malishevskyi/hostkeep"
  url "https://github.com/volodymyr-malishevskyi/hostkeep/archive/refs/tags/v0.2.1.tar.gz"
  sha256 "04630f433aa56d7f2096187e0aa4ca8a53bc718869ebca8d58d621a20385fcd6"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/volodymyr-malishevskyi/hostkeep.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "9a84514e95cdc2618ef7312c5e95d662b506ee015f7ead147a0aae8456708a01"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6b4c50aa87a86fb3d537a5f86533957d78679bbcad707cc5aabc92bbe4766979"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "cdf5a05e3fe09c1ed4dcca7b4f05b1167bd984637c1ac9ce87e595f23d5dbfc0"
    sha256 cellar: :any,                 arm64_linux:   "d6266738c39f831c815f9c6afc8fac4599f5fdcc50a83fcfa82e13f505f65808"
    sha256 cellar: :any,                 x86_64_linux:  "2eee01d4cd5be72d3ce0d9a4d169e7c450d2f6c494fad9d55a2724aa7cc30cf3"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"hostkeep", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/hostkeep --version")

    (testpath/"hosts").write <<~EOS
      127.0.0.1 localhost

      # @group Docker
      127.0.0.1 postgres.local
      # 127.0.0.1 kafka.local
      # @end
    EOS
    system bin/"hostkeep", "--file", testpath/"hosts", "on", "kafka.local"
    assert_match(/^127\.0\.0\.1\s+kafka\.local$/, (testpath/"hosts").read)

    entries = JSON.parse(shell_output("#{bin}/hostkeep --file #{testpath}/hosts list Docker --json"))
    assert_equal [["postgres.local"], ["kafka.local"]], entries.map { |entry| entry.fetch("hosts") }
    assert(entries.all? { |entry| entry.fetch("enabled") })

    output = shell_output("#{bin}/hostkeep --file #{testpath}/hosts --lang en off localhost 2>&1", 1)
    assert_match "localhost", output
    refute_match "panicked", output
  end
end
