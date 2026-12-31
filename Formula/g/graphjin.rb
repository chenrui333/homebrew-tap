class Graphjin < Formula
  desc "AI agent for your databases, APIs, files and code"
  homepage "https://deeporg.io/"
  url "https://github.com/dosco/deeporg/archive/refs/tags/v4.0.20.tar.gz"
  sha256 "bffd13970440fb205da51d0af1c06c9bcd7aa7fcb38da917f394060d73398f12"
  license "Apache-2.0"
  head "https://github.com/dosco/deeporg.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2a45e86a2f2241bb866a6e6fff1571a1892c458ff19264579784e3a169c82d64"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4418c62a809df143e01bf5fab38e70a1265182b07012749a971c6d6369d271c4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "46f2339b4dda0817ab6587a1bb55329cb39889f95a1aec4467ac270326b0164f"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "915ee23c61891cfb711fd6b1ee71f94752ddeff55add5a2d729bccfb11d3e015"
    sha256 cellar: :any,                 x86_64_linux:  "fde114dfdf15aa5d6c6d146a97c50f67319fb913df32ec98fc6761c1abdd0c9f"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    cd "cmd" do
      system "go", "mod", "download"
    end
  end

  def install
    ldflags = %W[
      -s -w
      -X main.version=#{version}
      -X main.commit=#{tap.user}
      -X main.date=#{time.iso8601}
      -X github.com/dosco/graphjin/serv/v4.version=#{version}
    ]

    cd "cmd" do
      system "go", "build", *std_go_args(ldflags:, output: bin/"deeporg")
    end

    # Upstream keeps the old command name as a link.
    bin.install_symlink "deeporg" => "graphjin"
    generate_completions_from_executable(bin/"deeporg", shell_parameter_format: :cobra)
  end

  def caveats
    <<~EOS
      GraphJin is now called DeepORG. The command is `deeporg`, and `graphjin` still works.

      Version 4 does not read version 3 project files or databases, and there is no
      automatic migration. Keep your version 3 files and start with a new store.
      The server needs a DEEPORG_SECRET_KEY of at least 32 characters. Create it once
      with `openssl rand -hex 32` and use the same key on every start.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/deeporg version")
    assert_match version.to_s, shell_output("#{bin}/graphjin version")

    # Save settings in a new encrypted store and read them back. The password must stay hidden.
    ENV["DEEPORG_SECRET_KEY"] = "homebrew-test-key-with-32-characters"
    ENV["DEEPORG_STORE"] = testpath/"store/store.db"
    mkdir "store"
    touch "store/store.db"
    settings = <<~YAML
      sources:
        - name: shop
          kind: database
          type: postgres
          host: localhost
          dbname: shop
          user: brew
          password: hidden-password
    YAML
    pipe_output("#{bin}/deeporg config apply", settings, 0)

    output = shell_output("#{bin}/graphjin config export")
    assert_match "name: shop", output
    assert_match "gjsecret://", output
    refute_match "hidden-password", output

    ENV["DEEPORG_SECRET_KEY"] = "another-test-key-with-32-characters"
    assert_match "different one", shell_output("#{bin}/deeporg config export 2>&1", 1)
  end
end
