class Graphjin < Formula
  desc "Build NodeJS / GO APIs in 5 minutes not weeks"
  homepage "https://graphjin.com/"
  url "https://github.com/dosco/graphjin/archive/refs/tags/v3.28.50.tar.gz"
  sha256 "c8afdf2b2ebe95ef932bb21ef082ebec9bc5dafa8b2e273486887e5330a5e151"
  license "Apache-2.0"
  head "https://github.com/dosco/graphjin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "180604f394035701440894a4fd36b1e36a341914b006ef4cbe92f454e5d492af"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c4769f2c17cef70aecf0bda52fd8dcd07baf4f8f42e5befab08db65eb0ba0718"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c610d0c39767d19d61bb6de35339055be1f59d26af6196b8d6b35f4f29af2f96"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "b50bacbb1723bb856d657bdc7131dfdc9f3e83bfe6279b234e9d8fc4d65f4d02"
    sha256 cellar: :any,                 x86_64_linux:  "c9c871cf4d9d242b777054674531a56d549137a87447a84cf5d504a84d143a03"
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
