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
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "87213ea4e08725e8db1e2cbe1414521a70989c0b3dcaa0f1fccfb29844b15e5d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "87213ea4e08725e8db1e2cbe1414521a70989c0b3dcaa0f1fccfb29844b15e5d"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:  "87213ea4e08725e8db1e2cbe1414521a70989c0b3dcaa0f1fccfb29844b15e5d"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "47b482c46d99fdf9f866846f33a25f9f48bc63ee2665833b14fd75a35983a8d5"
    sha256 cellar: :any,                 x86_64_linux:  "7a8fd52cf26f3cdf7bdb2fcc0c0f498521f4dde0b5d932d8c577268c1851b544"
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
