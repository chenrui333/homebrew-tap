class Openclacky < Formula
  desc "Token-efficient open-source AI Agent with skill system and IM integrations"
  homepage "https://github.com/clacky-ai/openclacky"
  url "https://github.com/clacky-ai/openclacky/archive/refs/tags/v1.5.33.tar.gz"
  sha256 "41cf9d60c934efe6f400121f059d6a9e6418d6ed9359d766bb7bbc7357171142"
  license "MIT"
  head "https://github.com/clacky-ai/openclacky.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ecb795e2df2c180784eb751e19fcdaf55a3c3895b93785ce68b4e767cf93f878"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "0645129a08e5249b49ee034e21245f5203a8db3257b708d92a1c07a423d63723"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0645129a08e5249b49ee034e21245f5203a8db3257b708d92a1c07a423d63723"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "1a72312e16b10ee2aca98641e393e4d2f8e3343e686c8767f1aa87421a7841d6"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "1a72312e16b10ee2aca98641e393e4d2f8e3343e686c8767f1aa87421a7841d6"
  end

  # TODO: Go back to `ruby` once the gemspec allows Ruby 4.1 (required_ruby_version is "< 4.1").
  depends_on "ruby@4.0"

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

    # Bundled scripts start with `#!/usr/bin/env ruby`, and ruby@4.0 is keg-only.
    env = { GEM_HOME: ENV["GEM_HOME"], PATH: "#{formula_opt_bin("ruby@4.0")}:$PATH" }
    %w[clacky openclacky clarky].each do |cmd|
      (bin/cmd).write_env_script libexec/"bin"/cmd, env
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
