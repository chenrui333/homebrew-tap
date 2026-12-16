class Semaphore < Formula
  desc "Modern UI and powerful API for Ansible, Terraform/OpenTofu/Terragrunt"
  homepage "https://filebrowser.org/"
  url "https://github.com/semaphoreui/semaphore/archive/refs/tags/v2.20.25.tar.gz"
  sha256 "335990ed8952f532993132acb468979cd52692c6f6d415cc74c2c056a6fcb83d"
  license "MIT"
  head "https://github.com/semaphoreui/semaphore.git", branch: "develop"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d1fad538424566256da770d11167fa5a8ec68de399d81cd94a949693bc3b2d5b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "bf6b0f03a7eb784bd2180f56e5e97c091b48006d64dc8ad0fbc88614e7e7fd33"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b91c01d019b8eaf4c29aad8d539cd0d6c13dfe26c59f91919c51df2d3ffb46e4"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "aca0791a064720998b631205e4eeb020eab150e2bfc2a8ac6d1f23fd07e612f4"
    sha256 cellar: :any,                 x86_64_linux:  "f5e08ee2f47f4f11ec39c911657919c2605e22da620fecc5d5b93aa037ebfea1"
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
