class Brows < Formula
  desc "GitHub release browser for the terminal"
  homepage "https://github.com/rubysolo/brows"
  url "https://github.com/rubysolo/brows/archive/refs/tags/v0.1.3.tar.gz"
  sha256 "d10d13f2fcaa4208f50b872971ea198fcdbebaedb710dbbe1cd70d3210cc9562"
  license "MIT"
  head "https://github.com/rubysolo/brows.git", branch: "main"

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/brows version", 1)

    assert_match "no default organization configured", shell_output("#{bin}/brows brew", 1)

    (testpath/".config/brows.yml").write "default_org: homebrew\n"
    output = shell_output("GITHUB_OAUTH_TOKEN=test #{bin}/brows brew not-a-version 2>&1", 1)
    assert_match "Error parsing current version", output
    refute_match "panic:", output
  end
end
