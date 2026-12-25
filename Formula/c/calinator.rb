class Calinator < Formula
  desc "Terminal calendar with Google, Outlook, iCloud and CalDAV sync"
  homepage "https://github.com/smanookian/calinator"
  url "https://github.com/smanookian/calinator/archive/refs/tags/v0.2.8.tar.gz"
  sha256 "60d65cee280f0767d96405a6c902d0cfd5b5fbc184e86e47d1aa8413ac78c20a"
  license "MIT"
  head "https://github.com/smanookian/calinator.git", branch: "main"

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
