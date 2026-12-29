class Openclacky < Formula
  desc "Token-efficient open-source AI Agent with skill system and IM integrations"
  homepage "https://github.com/clacky-ai/openclacky"
  url "https://github.com/clacky-ai/openclacky/archive/refs/tags/v1.5.32.tar.gz"
  sha256 "c4c25160bd4f5bb55f3b91373f880be96f66015aebea6eb0cebc5e57e53867c6"
  license "MIT"
  revision 1
  head "https://github.com/clacky-ai/openclacky.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "17ebc023c0fbad5b10e8f6e49b0ef6f9117c537af1ae153df7e94b62e1fda7ea"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "3b52b33e25cd0210ee6d8d19173e189487fe54bb1027f6f5d721ea78d49d0fa6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3b52b33e25cd0210ee6d8d19173e189487fe54bb1027f6f5d721ea78d49d0fa6"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "8cb41241b71d9bf05430c7b5a352d232779b4ba4e7210c0311388f8eefe8f53d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "8cb41241b71d9bf05430c7b5a352d232779b4ba4e7210c0311388f8eefe8f53d"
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
