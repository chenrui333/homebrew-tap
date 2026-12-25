class Octocov < Formula
  desc "Toolkit for collecting code metrics"
  homepage "https://github.com/k1LoW/octocov"
  url "https://github.com/k1LoW/octocov/archive/refs/tags/v0.83.5.tar.gz"
  sha256 "d66ea377da210c955c352e5ad1bfefaa1eb1169eaad8f3750b0eb907ec849a3e"
  license "MIT"
  head "https://github.com/k1LoW/octocov.git", branch: "main"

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
