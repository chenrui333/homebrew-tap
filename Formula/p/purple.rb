class Purple < Formula
  desc "Terminal SSH config manager and cockpit for your servers"
  homepage "https://github.com/erickochen/purple"
  url "https://github.com/erickochen/purple/archive/refs/tags/v4.7.0.tar.gz"
  sha256 "a94a14376b122c10ed9ac047773d1b55d3f833875e112ba87113874eb95d4506"
  license "MIT"
  head "https://github.com/erickochen/purple.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8718bab63274864bd5c086224701bc2773b6912550802056685a91bbb1831095"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "bd956aab0c96cf75cc9d2db6536e9ab23f3a5cc579681ea0ffda27c6f9debb21"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "583cf1c1402dd102310f85cb70fc7898250f58de28eb11fda627fe59907523fe"
    sha256 cellar: :any,                 arm64_linux:   "eadba09f0ff74d8d919296107f28aa317fe4c944a57a506a5ea857a4a7b71482"
    sha256 cellar: :any,                 x86_64_linux:  "82573b1b083c90e714a657c382550645687c0907335ff8f6bb0a373390e2af18"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/purple --version 2>&1")

    (testpath/"ssh_config").write <<~EOS
      Host tap-test
        HostName 127.0.0.1
        User nobody
    EOS

    output = shell_output("#{bin}/purple --list --config #{testpath}/ssh_config")
    assert_match "tap-test", output
  end
end
