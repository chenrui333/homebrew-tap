class Calinator < Formula
  desc "Terminal calendar with Google, Outlook, iCloud and CalDAV sync"
  homepage "https://github.com/smanookian/calinator"
  url "https://github.com/smanookian/calinator/archive/refs/tags/v0.2.9.tar.gz"
  sha256 "90ac58aba50894f22c368f7f72bf83a5af7b0b4afbc2a63d8406602e2c8310b4"
  license "MIT"
  head "https://github.com/smanookian/calinator.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a178763c15c5cc2fcd1825754a9a7c751aeb1376789985567784de685646b641"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "5c95ba48ca5bbaf40ae3d7d5d638f72a3e9657f5ce9bd8e4e9cb9ce83dc56374"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c17d0665c07a4dff04eecb7fcd0c13e09beeec5948d8c74c1ee193c7518d2c94"
    sha256 cellar: :any,                 arm64_linux:   "b3fbbc2c7df3ba9ba0ca74608ea9f196cf52bc859043b7afc8a8ab1ae19434b8"
    sha256 cellar: :any,                 x86_64_linux:  "002c3758e2c59f818abb21ff754a30745ce1b21f45a396378c7f04d0716a48b5"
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
