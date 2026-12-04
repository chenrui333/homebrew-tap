class Openclacky < Formula
  desc "Token-efficient open-source AI Agent with skill system and IM integrations"
  homepage "https://github.com/clacky-ai/openclacky"
  url "https://github.com/clacky-ai/openclacky/archive/refs/tags/v1.5.28.tar.gz"
  sha256 "0f132e86548a9db2b76b94e769a36bee091dc5b5f0704613b4afb96b73397ba8"
  license "MIT"
  head "https://github.com/clacky-ai/openclacky.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2e1dbefcf4107dee6e1f13d77eaeee4ba1309a70fa7db028114f4d3039a13ea5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "18a3452cd5b36466a1b7b7f7d6cbe01b7b9325cd25e18d638f8da37426ec6d58"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "18a3452cd5b36466a1b7b7f7d6cbe01b7b9325cd25e18d638f8da37426ec6d58"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "1979a7f804b4c7b9ec320defab3454f5db7f1447cfeb5792303d01275c19d3c4"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "1979a7f804b4c7b9ec320defab3454f5db7f1447cfeb5792303d01275c19d3c4"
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
