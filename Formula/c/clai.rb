class Clai < Formula
  desc "Command-line artificial intelligence - Your local LLM context-feeder"
  homepage "https://github.com/baalimago/clai"
  url "https://github.com/baalimago/clai/archive/refs/tags/v1.14.0.tar.gz"
  sha256 "dd66a5dc4731dd6aa1c73ec9a5fde4fcc71899d6146382923b0b4da78484e38f"
  license "MIT"
  head "https://github.com/baalimago/clai.git", branch: "main"

  # Ignore release candidates and rebuild tags such as `v1.10.22-r1`.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "791eb935fbcca18a199906d52206bf1523116cafadf255cfc314ebaba0e0fbfd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b97678bdafe1217dba9c43316c5e25a77a5560072ff0a0fb601f2771826db474"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b97678bdafe1217dba9c43316c5e25a77a5560072ff0a0fb601f2771826db474"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "30ed8ecbd647f75edce0424bc497a34c51a0826a8bd7bc6a9fa6b08695d2b3e2"
    sha256 cellar: :any,                 x86_64_linux:  "ec3c8ef5a2c44e18ffbfb21c48d72d53db8d14a858335b1d9fb9853e1c8b3b8c"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/baalimago/clai/internal/version.BuildVersion=#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"clai", "completion", shells: [:bash, :zsh])
    (man1/"clai.1").write Utils.safe_popen_read(bin/"clai", "man")
  end

  test do
    assert_match "version: #{version}", shell_output("#{bin}/clai version")

    ENV["CLAI_CONFIG_DIR"] = testpath/"clai"
    (testpath/"clai/profiles/brew.json").write <<~JSON
      { "model": "test", "tools": [], "prompt": "Be terse. Second sentence." }
    JSON
    output = shell_output("#{bin}/clai config list profile")
    assert_match 'name=brew model=test tools=[] prompt="Be terse."', output
  end
end
