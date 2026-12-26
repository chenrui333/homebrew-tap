class Smartcat < Formula
  desc "Pipe text through language models from the command-line"
  homepage "https://github.com/efugier/smartcat"
  url "https://github.com/efugier/smartcat/archive/refs/tags/2.2.0.tar.gz"
  sha256 "17f88fa0e4ce8b7bc4b98f8f953b788086b84201d2e52ee25e17b9f3ade87e6f"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/efugier/smartcat.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "75b214fb766c90a6edb547e2943ee12b08eba2ae67e50bcda28621c353db26b7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7e78eaf7d8025ba289a7db13fec231c17a4d3273e67dbd9fd836915088f5e3d5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c3de700ccdb65b697ddafdfd43a5674cbf7e2b26b4be0408a22bf8c980be02e3"
    sha256 cellar: :any,                 arm64_linux:   "ae83030b9b1a6c317b310d06ea256724fb69e772461e8d70ef0fdd453c69e4cc"
    sha256 cellar: :any,                 x86_64_linux:  "8b38f2076f2d4f3fcb65cbb7a906c3a6ce9092bfe0e6e010d03c925d92ea8331"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sc --version")

    ENV["SMARTCAT_CONFIG_PATH"] = testpath
    (testpath/".api_configs.toml").write <<~TOML
      [openai]
      url = "http://127.0.0.1"
    TOML
    (testpath/"prompts.toml").write <<~TOML
      [summarize]
      api = "openai"
      char_limit = 10

      [[summarize.messages]]
      role = "user"
      content = "Summarize: #[<input>]"
    TOML

    # The expanded prompt exceeds the limit, so it is declined before any request.
    output = pipe_output("#{bin}/sc summarize", "hello from homebrew", 0)
    assert_match "The number of chars in the input 30 is greater than the set limit 10", output
    assert_match "exiting...", output
  end
end
