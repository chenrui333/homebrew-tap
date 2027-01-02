class Octocov < Formula
  desc "Toolkit for collecting code metrics"
  homepage "https://github.com/k1LoW/octocov"
  url "https://github.com/k1LoW/octocov/archive/refs/tags/v0.83.6.tar.gz"
  sha256 "e50972101b9711420b109cf9f1cb292526cd2714158dfc7fe941971b32797f58"
  license "MIT"
  head "https://github.com/k1LoW/octocov.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "081e5cfcdbb9c078f29791e9f447276895033603544670ae8c4c222e03540efd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c0f67f939337288767e777ff3484b893589a8633bafc4d48562388f432de07bf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c0f67f939337288767e777ff3484b893589a8633bafc4d48562388f432de07bf"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "1d9535b0ddc8f80b1d0c955445afed8c560fe9ecc61b9b3ae38f3c81117aae68"
    sha256 cellar: :any,                 x86_64_linux:  "c8ae52515346686009f128c5b783dfcb19ff2b172669ea0cc9b26a25e027f2ca"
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
