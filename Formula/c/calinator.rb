class Calinator < Formula
  desc "Terminal calendar with Google, Outlook, iCloud and CalDAV sync"
  homepage "https://github.com/smanookian/calinator"
  url "https://github.com/smanookian/calinator/archive/refs/tags/v0.2.12.tar.gz"
  sha256 "10c5e8b0f5d1e7361401d6cd98084e62c5716df32cf347249c7f28e741f1da58"
  license "MIT"
  head "https://github.com/smanookian/calinator.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7f3241d9415529fd281a8c9862d23879d6022277adae44ca1de66219379d7a43"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "82dce661ad3c2cafadfb5f7bca80ec7e6b651933213ee8f03224b381f26d9942"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9abfebf3b3fbd5d7f616a0ada4dfee470066a017dac19cb210d3395683c69e58"
    sha256 cellar: :any,                 arm64_linux:   "de34b09ae7d1b9711af8d9c2fde3d9af1a217699b2b333e2b33165130054d215"
    sha256 cellar: :any,                 x86_64_linux:  "3fa7d247763509ba8a013d0ed302bdd94d397f9becefb47444adb408e154218d"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Make the self-updater defer to Homebrew the way it defers to Nix.
    inreplace "src/update.rs" do |s|
      s.gsub! 'exe.starts_with("/nix/store")', 'exe.components().any(|c| c.as_os_str() == "Cellar")'
      s.gsub! "It was installed with Nix, so Nix updates it.", "Homebrew installed it, so Homebrew updates it."
      s.gsub! "nix profile upgrade calinator", "brew upgrade calinator"
    end

    system "cargo", "install", *std_cargo_args
  end

  service do
    run [opt_bin/"calinator", "daemon"]
    keep_alive true
    log_path var/"log/calinator.log"
    error_log_path var/"log/calinator.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/calinator --version")

    ENV["TZ"] = "UTC"
    (testpath/"event.ics").write <<~EOS
      BEGIN:VCALENDAR
      VERSION:2.0
      PRODID:-//Homebrew//Test//EN
      BEGIN:VEVENT
      UID:pour@brew.sh
      DTSTAMP:20300101T000000Z
      DTSTART:20300107T120000Z
      DTEND:20300107T130000Z
      SUMMARY:Pour bottles
      END:VEVENT
      END:VCALENDAR
    EOS
    calinator = "#{bin}/calinator --db calendar.db"
    assert_match "Imported 1 event", shell_output("#{calinator} import event.ics")
    events = JSON.parse(shell_output("#{calinator} events list --from 2030-01-07 --to 2030-01-07 --json"))
    assert_equal ["Pour bottles"], events.map { |event| event.fetch("title") }
    assert_equal "2030-01-07T12:00:00+00:00", events.first.fetch("start")
  end
end
