class Graphjin < Formula
  desc "Build NodeJS / GO APIs in 5 minutes not weeks"
  homepage "https://graphjin.com/"
  url "https://github.com/dosco/graphjin/archive/refs/tags/v3.28.49.tar.gz"
  sha256 "cf08baf604c02af1af8fee855025bcac4b7d444f93a8c1f2c0facc193da68aec"
  license "Apache-2.0"
  head "https://github.com/dosco/graphjin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b70032ac1addac1707f3153e79f281fbb864835feeba4d3340e0bc574992a8e5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c11f8b3ff0954594c0ff3920ac9fe8c179847ce804dd4195d872193ef579834a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2c907e24e03b886ead5c6f20cb9094af3e3fa2766c390a7b8da1b60b6f14b3ee"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "65f14656f0db1f7db8a94e5d8d4e5449001fa364400d0e109d5d6e153edec14f"
    sha256 cellar: :any,                 x86_64_linux:  "fa9d44022f733a9ad23b3c9af181456dc0493c1e7f35adad375655425e06f6aa"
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
