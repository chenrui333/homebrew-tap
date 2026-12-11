class Openclacky < Formula
  desc "Token-efficient open-source AI Agent with skill system and IM integrations"
  homepage "https://github.com/clacky-ai/openclacky"
  url "https://github.com/clacky-ai/openclacky/archive/refs/tags/v1.5.30.tar.gz"
  sha256 "b6be0f5a866e11a1b602e340b1a76de5cba30af808fa9293c9901799b0eda355"
  license "MIT"
  head "https://github.com/clacky-ai/openclacky.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "80d8b85b9f9bf69b1038d8db722b7883b65b8f41f9c2074dd7539e24fa1cf533"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "bb065a2dae36b7450aaa6440eec27f7b6dccc99d56270a59a94273688f539321"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "bb065a2dae36b7450aaa6440eec27f7b6dccc99d56270a59a94273688f539321"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "7558d7ce6469014f1a0a084094c4cb7f4e6cfb2fd0148b4f6dd44244e7c6efd9"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "7558d7ce6469014f1a0a084094c4cb7f4e6cfb2fd0148b4f6dd44244e7c6efd9"
  end

  depends_on "ruby"

  deny_network_access!

  def fetch
    # Bundler still generates executables for the `gemspec` path gem; keep them out of HOMEBREW_PREFIX.
    ENV["GEM_HOME"] = buildpath/".bundle-gems"
    system "bundle", "cache", "--no-install"
    rm_r buildpath/".bundle-gems"
  end

  def install
    ENV["GEM_HOME"] = libexec

    system "git", "init"
    # The gemspec packages `git ls-files`; keep the fetched gem cache out of the gem.
    system "git", "add", ".", ":!vendor/cache"
    system "gem", "build", "openclacky.gemspec"
    # Resolve runtime dependencies from the gems cached by `fetch`.
    cd "vendor/cache" do
      system "gem", "install", "--local", "--no-document", buildpath/"openclacky-#{version}.gem"
    end

    %w[clacky openclacky clarky].each do |cmd|
      (bin/cmd).write_env_script libexec/"bin"/cmd, GEM_HOME: ENV["GEM_HOME"]
    end
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a CLI version check when available.
    gem_spec = Gem::Specification.load((libexec/"specifications/openclacky-#{version}.gemspec").to_s)
    assert_equal version.to_s, gem_spec.version.to_s

    output = with_env("CLACKY_TELEMETRY" => "0") do
      shell_output("#{bin}/clacky agent --list --path #{testpath}")
    end
    assert_match "No sessions found.", output
  end
end
