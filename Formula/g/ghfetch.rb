# framework: cobra
class Ghfetch < Formula
  desc "Fetch GitHub user information and show like neofetch"
  homepage "https://github.com/orangekame3/ghfetch"
  url "https://github.com/orangekame3/ghfetch/archive/refs/tags/v0.0.19.tar.gz"
  sha256 "ad7199da9a19d966fa88c14f5365d076661390b014653932ff7e7a39845d0431"
  license "MIT"
  revision 1
  head "https://github.com/orangekame3/ghfetch.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b66b94c71147a482456bb131bde686251b518841ac733a12ee86614703a30455"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "621408cc401048983c949990ae6ea025eb08a48072f788c6153f8a17ae81d2e1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "621408cc401048983c949990ae6ea025eb08a48072f788c6153f8a17ae81d2e1"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "99fc2c4d6bfbdf4b1ecff1e9cb8b374b64ba6a047f4f48b636705be5896f1232"
    sha256 cellar: :any,                 x86_64_linux:  "18b255a94cb8be6ce951ffdc1d6acd535ec38d3566b866d13d70c5f9692c367c"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ghfetch --version")

    # Fails in Linux CI with `/dev/tty: no such device or address`
    return if OS.linux? && ENV["HOMEBREW_GITHUB_ACTIONS"]

    # $ /opt/homebrew/Cellar/ghfetch/0.0.19/bin/ghfetch -u orangekame3 --access-token $GH_TOKEN
    #                ..--===++=-.
    #               .++++++++++++=
    #                 ..-==++++++#-
    #                       =#+++++       .-=+++-
    #                       .=-----.     =#+++++++
    #                    .. +++++++++==..++#++++++
    #                 -=+##-=#+##########-.=+###+.
    #               -+###+#+.+######+##+--==-=-.          User: orangekame3
    #             -+##+++##+.-==+++##+--+###+             -----------------
    #            =#++++##+=-++++====--+####+#=            Name: Takafumi Miyanaga
    #           .+++###+=-=#########=-#+######..-...      Repos: 54
    #          .======--=############.+#####+#-.###++=.   Followers: 33
    #   .----. =#+++++.+#+###########+.#######.-#++++##-  Following: 53
    #  =++++++ =+++++#=-#+###########+.-==++++ =++++++++  Total Stars Earnd: 586
    # =++++++= +++++++#-=##########+--++++===     =#+++=  Total Commit This Year: 339
    # -=--...  =++++++#= =+++####+--+#######-      ++++-  Total PRs: 288
    #          -++++++--========--+##++++#+-       -+++   Total Issues: 18
    #           =++=--=+#####++=.+#+++##+=          =+.   -----------------
    #            ..-=++++++++++#=-####+-.               ████████████████████████
    #              .=+++++++++##+.==-.
    #                 ..--=----..
    #                    .+==+-
    #                    +++++=
    #                   -+++++-
    #                   -==--.

    token = "ghp_fake1234567890"
    output = shell_output("#{bin}/ghfetch -u orangekame3 --access-token #{token} 2>&1", 1)
    assert_match "termbox: error while reading terminfo data: EOF", output
  end
end
