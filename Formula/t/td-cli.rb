class TdCli < Formula
  desc "Task management for AI-assisted development"
  homepage "https://github.com/marcus/td"
  url "https://github.com/marcus/td/archive/refs/tags/v0.71.1.tar.gz"
  sha256 "3cd2a199c69f4d6e8e7fbad5c62da382ec1cc57100f0b0acf51138db06d92299"
  license "MIT"
  head "https://github.com/marcus/td.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "1495521a1d6610c06c3cb26ce421e2cb80fe2556f41d732eadb0b54a216648e1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7d62f065b8907d8d3b0f63e7707e71bb8699e212d19d6d91599d666c24d4de53"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "7d62f065b8907d8d3b0f63e7707e71bb8699e212d19d6d91599d666c24d4de53"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "de3308180fa07647e440964c3c86d321659c52260426151b3a5dde0a249bb850"
    sha256 cellar: :any,                 x86_64_linux:  "0b23c492ca2abbe12ea912f84fe4f66a55293346913937350193becf0d0c6862"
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
