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
    manifest_sha256 "a6f491232b65e443774225d3ba97fc5715895e6713e153594184c9bd4cb49935"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e7d23c362dc35f86681913ebdaa58ba3c55de1fff61f80e027822f5e81a361ee"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e7d23c362dc35f86681913ebdaa58ba3c55de1fff61f80e027822f5e81a361ee"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "2aa0ad03358bda66894fd1b032369c7631164ef08d21a478735faf59f49ed36a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "2aa0ad03358bda66894fd1b032369c7631164ef08d21a478735faf59f49ed36a"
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
