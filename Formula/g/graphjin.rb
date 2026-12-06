class Graphjin < Formula
  desc "Build NodeJS / GO APIs in 5 minutes not weeks"
  homepage "https://graphjin.com/"
  url "https://github.com/dosco/graphjin/archive/refs/tags/v3.28.6.tar.gz"
  sha256 "760f05989cdb934f252cac97f7ccbe49f9f489da6a3f864b62b7c68df273e747"
  license "Apache-2.0"
  head "https://github.com/dosco/graphjin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0f03dc80e7e853177956602ba419bd44388cadfe96bb0dbcbe7b1244e5c99b82"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c570b640fcfc358059405e75473e401d85d96991fb8263bbab379bfa012a593f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b2fd2b35c40be48ccb138347cdfc530b58f0842b73b6ff45c509f5fab5bc27b6"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "cd7f47fb1ec5a402e59058d9f3113dfe5090cd01b65f051d1c139dbfe2414cbb"
    sha256 cellar: :any,                 x86_64_linux:  "f820f22c6ddb16ffe8ffacefe52dd8ea6d0281dda0b3bd7686e7db939697fd36"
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
      -X github.com/dosco/graphjin/serv/v3.version=#{version}
    ]

    cd "cmd" do
      system "go", "build", *std_go_args(ldflags:)
    end

    generate_completions_from_executable(bin/"graphjin", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/graphjin version")

    system bin/"graphjin", "serve", "new", "myapp"
    assert_path_exists testpath/"myapp"
    assert_match "app_name: \"Myapp Development\"", (testpath/"myapp/dev.yml").read
  end
end
