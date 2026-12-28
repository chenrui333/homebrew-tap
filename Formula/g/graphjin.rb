class Graphjin < Formula
  desc "AI agent for your databases, APIs, files and code"
  homepage "https://deeporg.io/"
  url "https://github.com/dosco/deeporg/archive/refs/tags/v4.0.4.tar.gz"
  sha256 "91941535d4b71fbf018fd7b21b29a29bbd3e610a4e3067cf52bb10b1f617b649"
  license "Apache-2.0"
  head "https://github.com/dosco/deeporg.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "755bcb9b6940c22bbcdcfb0c0e10b85714e3f293fce38abad073ec2dd857fe88"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "ce9d1ad96f4776dda4cefed0b7b79c4960012107358313f4d4da2c6a8a0ad258"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "318e709d532f5a3d45fa3965470689895e59cf101afad46033985c0db1cc5afd"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "f900602588126ee3cc32496df604584a702fe68ab19087117e86c6415333af98"
    sha256 cellar: :any,                 x86_64_linux:  "c2fe5ae1cdfca29800a8eaf2ba50ba4ea3bb00963436952b1421407192a85950"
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
