class Pillager < Formula
  desc "Search file systems for secrets and other sensitive information"
  homepage "https://github.com/brittonhayes/pillager"
  url "https://github.com/brittonhayes/pillager/archive/refs/tags/v0.12.4.tar.gz"
  sha256 "404368fe6062eb96a251254d83e2cdd2ce4c9249c3ccc9aa15cb0a89f606866a"
  license "MIT"
  head "https://github.com/brittonhayes/pillager.git", branch: "main"

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-s -w -X github.com/brittonhayes/pillager/internal/commands.version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/pillager"

    generate_completions_from_executable(bin/"pillager", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pillager version")

    (testpath/"pillager.toml").write <<~TOML
      [[rules]]
      id = "brew-token"
      description = "Brew token"
      regex = '''brew_[0-9a-f]{16}'''
    TOML
    sample = "brew_#{"0a1b2c3d" * 2}"
    (testpath/"src/app.env").write "SAMPLE=#{sample}\n"
    (testpath/"clean/app.env").write "SAMPLE=\n"

    findings = JSON.parse(shell_output("#{bin}/pillager hunt --config pillager.toml src"))
    assert_equal [sample], findings.map { |finding| finding["Secret"] }
    assert_equal "src/app.env", findings.first["File"]
    assert_equal "[]\n", shell_output("#{bin}/pillager hunt --config pillager.toml clean")
  end
end
