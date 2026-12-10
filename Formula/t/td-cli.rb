class TdCli < Formula
  desc "Task management for AI-assisted development"
  homepage "https://github.com/marcus/td"
  url "https://github.com/marcus/td/archive/refs/tags/v0.71.1.tar.gz"
  sha256 "3cd2a199c69f4d6e8e7fbad5c62da382ec1cc57100f0b0acf51138db06d92299"
  license "MIT"
  head "https://github.com/marcus/td.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "03138ffcc59152bfff30b7b648206a32336f3625f743e92dc0ba57b5d632c16d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "ba306d5eba23b1e48661a292cbb6b5ef8af5eb986f275ee4d2d8df27e8458d22"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "ba306d5eba23b1e48661a292cbb6b5ef8af5eb986f275ee4d2d8df27e8458d22"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "b1af5bb5f4046951aff59f7e011e3453f6fad4aa3e260908833f2b0787028184"
    sha256 cellar: :any,                 x86_64_linux:  "cf9fc34d38b19502a1e0db884935e2af35eb2b2fbc36e35e123fc02d8415bd4d"
  end

  depends_on "go" => :build

  conflicts_with "td", because: "both install `td` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}", output: bin/"td")
    generate_completions_from_executable(bin/"td", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/td version")

    system bin/"td", "init"
    system bin/"td", "create", "Verify source-built task tracking", "--type", "task"
    tasks = JSON.parse(shell_output("#{bin}/td list --json"))
    assert_equal "Verify source-built task tracking", tasks.fetch(0).fetch("title")
    assert_equal "open", tasks.fetch(0).fetch("status")
  end
end
