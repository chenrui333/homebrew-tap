class Pacseek < Formula
  desc "Terminal interface for searching and installing Arch Linux packages"
  homepage "https://github.com/moson-mo/pacseek"
  url "https://github.com/moson-mo/pacseek/archive/refs/tags/v1.8.7.tar.gz"
  sha256 "e18c4af4d1a0f3208a3d5a0c954ad90153f7da2ab2f23b9e17ece660cb872f61"
  # The binary links go-pacmanconf, which is GPL-3.0.
  license all_of: ["MIT", "GPL-3.0-only"]
  revision 1
  head "https://github.com/moson-mo/pacseek.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b2cc46270b0c7ad6d055dc9d9c6d61014e02e1b465fb570adcf69ae669607d71"
    sha256 cellar: :any, arm64_linux:  "121d2965c288c8a81ce2825422e8192ef341ad3d64315b8177152fe6f066f838"
    sha256 cellar: :any, x86_64_linux: "42613ab3914e70c0d34844eb6e1ed14f31f0dfeb21781e68ebac10a71b10e753"
  end

  depends_on "go" => :build
  depends_on :linux
  depends_on "makepkg" # provides libalpm and pacman-conf

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # go-alpm links to libalpm through cgo.
    ENV["CGO_ENABLED"] = "1"

    system "go", "build", *std_go_args
    man1.install "doc/pacseek.1"

    # go-pacmanconf is linked into the binary, so its license has to come with it.
    source = Utils.safe_popen_read("go", "list", "-m", "-f", "{{.Dir}}", "github.com/Morganamilo/go-pacmanconf").chomp
    (doc/"licenses/go-pacmanconf").mkpath
    cp "#{source}/LICENSE", doc/"licenses/go-pacmanconf"
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    ENV["XDG_CONFIG_HOME"] = testpath/"config"
    (testpath/"config/pacseek").mkpath
    (testpath/"config/pacseek/config.json").write <<~JSON
      {
        "PacmanDbPath": "#{testpath}/db",
        "PacmanConfigPath": "#{testpath}/pacman.conf"
      }
    JSON
    (testpath/"pacman.conf").write <<~INI
      [options]
      Architecture = auto

      [core]
      Server = file:///core

      [core]
      Server = file:///core
    INI

    output = shell_output("#{bin}/pacseek 2>&1", 1)
    assert_match "Error during pacseek initialization", output
    assert_match "could not find or read directory", output

    # libalpm rejects the repeated repository that pacman-conf reads from the file.
    (testpath/"db").mkpath
    output = shell_output("#{bin}/pacseek 2>&1", 1)
    assert_match "database already registered", output
    refute_match "panic", output
  end
end
