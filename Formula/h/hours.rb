class Hours < Formula
  desc "Time tracking toolkit for the terminal"
  homepage "https://github.com/dhth/hours"
  url "https://github.com/dhth/hours/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "d81b3ace7f7913f9e6bf174894f66f7509f05830a29debd4cf2f56507e76f0db"
  license "MIT"
  head "https://github.com/dhth/hours.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b65ea06fd3245509ba3dc569d3fc57091ef20cc7b0628f6a799b2d9e2ce34c1b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "baa1706325a35355351f59b131396780505120efa4471dd37b8bfa55a5b20e8e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "baa1706325a35355351f59b131396780505120efa4471dd37b8bfa55a5b20e8e"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "df4ed3056cfbd81f2f04a786856098929034273b3fd3774089616e6152f9f1be"
    sha256 cellar: :any,                 x86_64_linux:  "f481f7492dc09568646dad75dec884bf242db0d70b6b83d631919446d69a4987"
  end

  depends_on "go" => :build

  uses_from_macos "sqlite" => :test

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    assert_match "db file needs to end with .db", shell_output("#{bin}/hours log --dbpath hours.txt 2>&1", 1)

    system bin/"hours", "log", "--plain", "--dbpath", "hours.db"
    (testpath/"entry.sql").write <<~SQL
      INSERT INTO task (summary, secs_spent, active, created_at, updated_at)
      VALUES ('Write formula', 5400, 1, '2024-06-08 00:00:00', '2024-06-08 00:00:00');
      INSERT INTO task_log (task_id, begin_ts, end_ts, secs_spent, comment, active)
      VALUES (1, '2024-06-08 10:30:00', '2024-06-08 12:00:00', 5400, 'Packaging', 0);
    SQL
    system "sqlite3", "hours.db", ".read entry.sql"

    output = shell_output("#{bin}/hours stats 2024/06/08 --plain --dbpath hours.db")
    assert_match(/Write formula.*1h 30m/, output)
  end
end
