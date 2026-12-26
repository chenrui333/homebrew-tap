class Sunbeam < Formula
  desc "Command-line launcher that builds interfaces from simple scripts"
  homepage "https://sunbeam.pomdtr.me/"
  url "https://github.com/pomdtr/sunbeam/archive/refs/tags/v1.0.1.tar.gz"
  sha256 "c1dba0ece7de6e508d48773dbdc76bad4716a5ff917cd7138be498788413e633"
  license "MIT"
  head "https://github.com/pomdtr/sunbeam.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "258563d59a8f35644f26d0fdc8fec5f1396068b2c5add9f27837b25c6f086656"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "72d41b87aeefd06e812cff574d26c3cff66389093b325cc3772fabd2dfe651cc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "72d41b87aeefd06e812cff574d26c3cff66389093b325cc3772fabd2dfe651cc"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "afe61442387e4edace33bdad8a31fd1e076c7975953ada07ff5ddc86e4878476"
    sha256 cellar: :any,                 x86_64_linux:  "31d4932ad87af18048f062675213fe900b8333e6ea3fafa9d3ff9e69ffaf5608"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/pomdtr/sunbeam/internal/cli.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:)

    # Skip loading a user configuration while generating completions.
    with_env(SUNBEAM: "1") do
      generate_completions_from_executable(bin/"sunbeam", shell_parameter_format: :cobra)
    end
  end

  test do
    ENV["SUNBEAM_CONFIG"] = testpath/"sunbeam.json"
    (testpath/"sunbeam.json").write "{}"
    assert_match version.to_s, shell_output("#{bin}/sunbeam version 2>&1")

    (testpath/"greeter.sh").write <<~SH
      #!/bin/sh
      if [ "$#" -eq 0 ]; then
        echo '{"title": "Greeter", "commands": [{"name": "hi", "title": "Say hi", "mode": "detail",
          "params": [{"name": "name", "title": "Name", "type": "string"}]}]}'
        exit 0
      fi
      echo "payload: $1"
    SH
    system bin/"sunbeam", "extension", "install", testpath/"greeter.sh"
    assert_match "greeter.sh", (testpath/"sunbeam.json").read

    output = pipe_output("#{bin}/sunbeam greeter hi --name Homebrew", "query", 0)
    assert_match '"command":"hi"', output
    assert_match '"params":{"name":"Homebrew"}', output
  end
end
