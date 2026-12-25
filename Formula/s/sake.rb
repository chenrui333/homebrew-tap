class Sake < Formula
  desc "Task runner for local and remote hosts"
  homepage "https://sakecli.com"
  url "https://github.com/alajmo/sake/archive/refs/tags/v0.18.0.tar.gz"
  sha256 "47ffa4c793f2ff1ed3be45387953e76e417cb96d284c8c9682ae4cbab88bd31b"
  license "MIT"
  head "https://github.com/alajmo/sake.git", branch: "main"

  depends_on "go" => :build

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
