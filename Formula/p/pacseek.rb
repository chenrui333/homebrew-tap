class Pacseek < Formula
  desc "Terminal interface for searching and installing Arch Linux packages"
  homepage "https://github.com/moson-mo/pacseek"
  url "https://github.com/moson-mo/pacseek/archive/refs/tags/v1.8.7.tar.gz"
  sha256 "e18c4af4d1a0f3208a3d5a0c954ad90153f7da2ab2f23b9e17ece660cb872f61"
  license "MIT"
  head "https://github.com/moson-mo/pacseek.git", branch: "main"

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
