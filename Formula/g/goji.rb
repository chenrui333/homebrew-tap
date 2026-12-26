class Goji < Formula
  desc "Create conventional commits with optional emojis"
  homepage "https://github.com/muandane/goji"
  url "https://github.com/muandane/goji/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "3a44879ce5c7a85bef80ddf60e953a75e37c7324763b4445954e112d1dcb692e"
  license "Apache-2.0"
  head "https://github.com/muandane/goji.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "64a5e21af0ac7ec112ac6f025240044ff5cb96c22e76583b2918b5d84e49a9b4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "83e6c4c37c231577a89fa9c9eddbe0722ca4c28e132dd40071d48d4220019fd9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "83e6c4c37c231577a89fa9c9eddbe0722ca4c28e132dd40071d48d4220019fd9"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "94d07affe88268b57ecf00bf88046425d12ffecbfb48c0ae5308679a63a0127e"
    sha256 cellar: :any,                 x86_64_linux:  "be7965a33cf017b7a5bb0e2c6914df5fb7805de1ab67b05e9d0cb56ed493ee7a"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X github.com/muandane/goji/cmd.version=#{version}")

    generate_completions_from_executable(bin/"goji", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/goji --version")

    system "git", "init"
    system "git", "config", "user.name", "BrewTestBot"
    system "git", "config", "user.email", "BrewTestBot@test.com"
    system bin/"goji", "init", "--repo"
    system "git", "add", ".goji.json"
    system bin/"goji", "--type", "feat", "--message", "add config"

    log = shell_output("git log -1 --pretty=%B")
    assert_match "feat: add config", log
    assert_match "Signed-off-by: BrewTestBot", log
    assert_match "Success: Your commit message follows", shell_output("#{bin}/goji check")

    (testpath/"message.txt").write "add config"
    output = shell_output("#{bin}/goji check -f message.txt")
    assert_match "does not follow the conventional commit format", output
  end
end
