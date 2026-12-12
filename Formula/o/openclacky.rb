class Openclacky < Formula
  desc "Token-efficient open-source AI Agent with skill system and IM integrations"
  homepage "https://github.com/clacky-ai/openclacky"
  url "https://github.com/clacky-ai/openclacky/archive/refs/tags/v1.5.30.tar.gz"
  sha256 "b6be0f5a866e11a1b602e340b1a76de5cba30af808fa9293c9901799b0eda355"
  license "MIT"
  head "https://github.com/clacky-ai/openclacky.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f15daf9dc448d2f1983f5f42c93b8937c507323d577b9ab1ce5a244838b3bf38"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c271db719d194108f86c9e0953fef83cce3c655d83870bf7feb8f5a453c31323"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c271db719d194108f86c9e0953fef83cce3c655d83870bf7feb8f5a453c31323"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "46371a238df1f4076a153954927ff9fa9e8a64b45b2f9e843024325a5717f431"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "46371a238df1f4076a153954927ff9fa9e8a64b45b2f9e843024325a5717f431"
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
