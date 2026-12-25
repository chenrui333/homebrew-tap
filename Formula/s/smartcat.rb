class Smartcat < Formula
  desc "Pipe text through language models from the command-line"
  homepage "https://github.com/efugier/smartcat"
  url "https://github.com/efugier/smartcat/archive/refs/tags/2.2.0.tar.gz"
  sha256 "17f88fa0e4ce8b7bc4b98f8f953b788086b84201d2e52ee25e17b9f3ade87e6f"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/efugier/smartcat.git", branch: "main"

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
