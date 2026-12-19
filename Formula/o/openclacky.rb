class Openclacky < Formula
  desc "Token-efficient open-source AI Agent with skill system and IM integrations"
  homepage "https://github.com/clacky-ai/openclacky"
  url "https://github.com/clacky-ai/openclacky/archive/refs/tags/v1.5.31.tar.gz"
  sha256 "fed703777d1391ccc689ce1a5737a71136cf62851a21dfc4a6baa57c1232a2ec"
  license "MIT"
  head "https://github.com/clacky-ai/openclacky.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "92c767b9d79d333105fce9c66ca0b534d8b05286baa4b24440635d37c60ec648"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "8ee745f7b59d86c2db536638de6f201e2b0a400e7bbd5787e18a4fba687d2fef"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "8ee745f7b59d86c2db536638de6f201e2b0a400e7bbd5787e18a4fba687d2fef"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "39aea0d5792276dcbcd034aab4b6f1de61be8849a8f3d55d005b56cb31e27e0a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "39aea0d5792276dcbcd034aab4b6f1de61be8849a8f3d55d005b56cb31e27e0a"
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
