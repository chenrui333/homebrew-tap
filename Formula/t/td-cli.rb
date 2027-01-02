class TdCli < Formula
  desc "Task management for AI-assisted development"
  homepage "https://github.com/marcus/td"
  url "https://github.com/marcus/td/archive/refs/tags/v0.72.0.tar.gz"
  sha256 "04cd13122022e7bd577b60c5e9cbacf4baa2e207606cb5ce64694ef3beee6c13"
  license "MIT"
  head "https://github.com/marcus/td.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "608a3caf108d8be71d138c47fb2b81f8b7301462f9bd3fcabac89e078a7a6f4b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "68bd7642afc6ddb3867a4607ccb841588de3a1b5dd861c43a1a8d24ee49e4102"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "68bd7642afc6ddb3867a4607ccb841588de3a1b5dd861c43a1a8d24ee49e4102"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "2040d06c2a80e9333d2ac40c0c44c055c0037e530a8351ec498fa6b1038bfd1b"
    sha256 cellar: :any,                 x86_64_linux:  "d920d45b84627fdf64880aa9dd0d6607bbfe8454c6601cd9bc0a7f1412fe56b1"
  end

  depends_on "go" => :build

  conflicts_with "td", because: "both install `td` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}", output: bin/"td")
    generate_completions_from_executable(bin/"td", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/td version")

    system bin/"td", "init"
    system bin/"td", "create", "Verify source-built task tracking", "--type", "task"
    tasks = JSON.parse(shell_output("#{bin}/td list --json"))
    assert_equal "Verify source-built task tracking", tasks.fetch(0).fetch("title")
    assert_equal "open", tasks.fetch(0).fetch("status")
  end
end
