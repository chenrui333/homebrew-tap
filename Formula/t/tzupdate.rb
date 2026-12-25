class Tzupdate < Formula
  desc "Set the system timezone based on IP geolocation"
  homepage "https://github.com/cdown/tzupdate"
  url "https://github.com/cdown/tzupdate/archive/refs/tags/3.1.0.tar.gz"
  sha256 "aebf678afd261852bd3ebf4689a9a7382c3e4e43a92864b77cbee2d26ec62e22"
  license "MIT"
  head "https://github.com/cdown/tzupdate.git", branch: "master"

  depends_on "rust" => :build
  depends_on :linux

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tzupdate --version")

    (testpath/"zoneinfo/Europe/Berlin").write "berlin"
    (testpath/"localtime").write "old"
    args = %W[
      --timezone Europe/Berlin
      --zoneinfo-path #{testpath}/zoneinfo
      --localtime-path #{testpath}/localtime
      --debian-timezone-path #{testpath}/timezone
      --always-write-debian-timezone
    ]
    output = shell_output("#{bin}/tzupdate #{args.join(" ")}")
    assert_match "Set system timezone to Europe/Berlin.", output
    assert_equal testpath/"zoneinfo/Europe/Berlin", (testpath/"localtime").readlink
    assert_equal "Europe/Berlin\n", (testpath/"timezone").read
  end
end
