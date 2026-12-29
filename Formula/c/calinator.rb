class Calinator < Formula
  desc "Terminal calendar with Google, Outlook, iCloud and CalDAV sync"
  homepage "https://github.com/smanookian/calinator"
  url "https://github.com/smanookian/calinator/archive/refs/tags/v0.2.12.tar.gz"
  sha256 "10c5e8b0f5d1e7361401d6cd98084e62c5716df32cf347249c7f28e741f1da58"
  license "MIT"
  head "https://github.com/smanookian/calinator.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "dc2fbe12166a67541c8ad0dc5ea2d6a4e5ad4a87f93e1c03fba9370f95e036f7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "bf6234b10fb91625ca3f5a0315a1957fa194253706eac291aeab58d5a574368a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c67043c2f3736792a0af54bd83c4e1c701e037170920b497a1a616e1ad8a9cd8"
    sha256 cellar: :any,                 arm64_linux:   "5800b7e00f43330b32bc7cff68390e6c9196056fe04a302222d02ffa12a013a1"
    sha256 cellar: :any,                 x86_64_linux:  "fcc3584caad3776f9b366387913ea99035a2ee3d14c657ca7b7a60ce7f6583b6"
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
