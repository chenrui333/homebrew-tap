class Goji < Formula
  desc "Create conventional commits with optional emojis"
  homepage "https://github.com/muandane/goji"
  url "https://github.com/muandane/goji/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "3a44879ce5c7a85bef80ddf60e953a75e37c7324763b4445954e112d1dcb692e"
  license "Apache-2.0"
  head "https://github.com/muandane/goji.git", branch: "main"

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
