class Sake < Formula
  desc "Task runner for local and remote hosts"
  homepage "https://sakecli.com"
  url "https://github.com/alajmo/sake/archive/refs/tags/v0.18.0.tar.gz"
  sha256 "47ffa4c793f2ff1ed3be45387953e76e417cb96d284c8c9682ae4cbab88bd31b"
  license "MIT"
  head "https://github.com/alajmo/sake.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a4121a5541042d7df2f825402699a5b2cbab20e2ccebebd71fb9eac4007feae0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b124339c01c4c0e9d86793e18c0efd90ef8491f24ad23706be8f0cfbbb4bc3b7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b124339c01c4c0e9d86793e18c0efd90ef8491f24ad23706be8f0cfbbb4bc3b7"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "e5a1c423be3dcbe39075dca8993894bc186b90211e467e563ed303348af2ea39"
    sha256 cellar: :any,                 x86_64_linux:  "3b904855a93d51748c346d1e5d08a6f131839688719a4885bc6ec0eb139d60f5"
  end

  depends_on "go" => :build

  on_linux do
    depends_on "openssh"
  end

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/alajmo/sake/cmd.version=#{version}
      -X github.com/alajmo/sake/cmd.commit=#{tap.user}
      -X github.com/alajmo/sake/cmd.date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)

    man1.install "core/sake.1"
    generate_completions_from_executable(bin/"sake", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sake --version")

    (testpath/"sake.yaml").write <<~YAML
      servers:
        local:
          host: localhost
          local: true
      tasks:
        sum:
          desc: Add numbers
          cmd: echo "sum=$((40 + 2))"
    YAML
    assert_match "Config Valid", shell_output("#{bin}/sake check")
    assert_equal [{ "desc" => "Add numbers", "task" => "sum" }],
                 JSON.parse(shell_output("#{bin}/sake list tasks --output json"))
    assert_match "sum=42", shell_output("#{bin}/sake run sum --all")
  end
end
