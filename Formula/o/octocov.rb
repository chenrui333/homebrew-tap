class Octocov < Formula
  desc "Toolkit for collecting code metrics"
  homepage "https://github.com/k1LoW/octocov"
  url "https://github.com/k1LoW/octocov/archive/refs/tags/v0.83.5.tar.gz"
  sha256 "d66ea377da210c955c352e5ad1bfefaa1eb1169eaad8f3750b0eb907ec849a3e"
  license "MIT"
  head "https://github.com/k1LoW/octocov.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7477da6c7c295e60ddcc805ef1ba4b6e1ac12712ac512bb3038347a6ddc27917"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "abd8a82ba3287150d03015632d5686f8aef4cd8c9661cf9c02ef2a96d1885416"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "abd8a82ba3287150d03015632d5686f8aef4cd8c9661cf9c02ef2a96d1885416"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "c2e29df7a7f92f6013697325b2c50233b1f2155f59e71f31087e24318d16a8c4"
    sha256 cellar: :any,                 x86_64_linux:  "8d325f176ec3c616905703c0b04d7e4328bf7f0bbef7db6d446929b5c07562da"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X github.com/k1LoW/octocov/version.Version=#{version}")

    generate_completions_from_executable(bin/"octocov", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/octocov --version")

    (testpath/".octocov.yml").write <<~YAML
      coverage:
        paths:
          - lcov.info
    YAML
    (testpath/"app.rb").write "puts 1\n" * 4
    (testpath/"lcov.info").write <<~EOS
      SF:app.rb
      DA:1,1
      DA:2,1
      DA:3,1
      DA:4,0
      end_of_record
    EOS
    output = shell_output("#{bin}/octocov ls-files")
    assert_match "75.0%", output
    assert_match "[3/4] app.rb", output
  end
end
