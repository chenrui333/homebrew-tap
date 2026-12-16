class Semaphore < Formula
  desc "Modern UI and powerful API for Ansible, Terraform/OpenTofu/Terragrunt"
  homepage "https://filebrowser.org/"
  url "https://github.com/semaphoreui/semaphore/archive/refs/tags/v2.20.26.tar.gz"
  sha256 "c0670ca007486a2105f242edc270090cb7fae87d6dcac936fc98b48eb263b334"
  license "MIT"
  head "https://github.com/semaphoreui/semaphore.git", branch: "develop"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "55d35c544554b82f21b28f8ff7b8ecabcda6b9a92c6b885b98e360d0546c2d05"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d63b0930ae479062bc00aad999142f91f07d95e9872e5f99c33e9012dd259ff5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d244e155f76017bd07cb8057d0875f39123ec8e8fddf3bdcc75a9978bd941836"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "de2c1b4821e04784a248b263c3c3beddd2be3fed552d9ddb368a2f3bdba84eae"
    sha256 cellar: :any,                 x86_64_linux:  "1471f9fa8b11cce7db877373a323f195d9fb722b0e8b5900cd631c80dcb1aebd"
  end

  depends_on "go" => :build
  depends_on "go-task" => :build
  depends_on "node" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
    system "task", "deps:fe"
  end

  def install
    system "task", "build:fe"

    ldflags = %W[
      -s -w
      -X github.com/semaphoreui/semaphore/util.Ver=#{version}
      -X github.com/semaphoreui/semaphore/util.Commit=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:, tags: "netgo"), "./cli"

    generate_completions_from_executable(bin/"semaphore", shell_parameter_format: :cobra)
  end

  service do
    run [opt_bin/"semaphore", "server", "--config", etc/"semaphore/config.json"]
    keep_alive true
  end

  def caveats
    <<~EOS
      Before starting the service, run `semaphore setup` and save the generated
      configuration to Homebrew's `etc/semaphore/config.json` path.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/semaphore version")

    output = shell_output("#{bin}/semaphore users list 2>&1", 1)
    assert_match "Cannot Find configuration", output
  end
end
