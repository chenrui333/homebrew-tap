class Tfjournal < Formula
  desc "Record Terraform runs with git context and timing"
  homepage "https://github.com/Owloops/tfjournal"
  url "https://github.com/Owloops/tfjournal/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "3c3e145141d1cd960bc28f80353c37ad39b8b7bcc39037b7cdb788ca01bef4d7"
  license "MIT"
  head "https://github.com/Owloops/tfjournal.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3011a5273a667e06944fde75b3a9698ac7b5bdffa3e95631a36c5b42ad9b3da7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "babea11516a45a9f11e5718d66024cef1812bda69794212eba2408b5c96128fc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "babea11516a45a9f11e5718d66024cef1812bda69794212eba2408b5c96128fc"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "aa5e7754d1a75a7a367f1237fb0192a8c898cc2e9d997132cf82aa9517be5abe"
    sha256 cellar: :any,                 x86_64_linux:  "c085a0f9666e5371fbad34af7e23fdc8adab2226d99e0ca4e4aad35ec45dbbe5"
  end

  depends_on "go" => :build
  depends_on "node" => :build

  deny_network_access!

  def fetch
    cd "web" do
      system "npm", "install", *std_npm_args(prefix: false)
    end
    system "go", "mod", "download"
  end

  def install
    cd "web" do
      system "npm", "run", "build"
    end
    rm_r buildpath/"server/dist" if (buildpath/"server/dist").exist?
    cp_r buildpath/"web/dist", buildpath/"server/dist"

    ldflags = [
      "-s",
      "-w",
      "-X main.version=#{version}",
      "-X main.commit=homebrew",
      "-X main.date=unknown",
    ].join(" ")

    system "go", "build", *std_go_args(ldflags:, output: bin/"tfjournal"), "."
    generate_completions_from_executable(bin/"tfjournal", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tfjournal --version")

    bin_dir = testpath/"bin"
    path_env = "#{bin_dir}:#{ENV["PATH"]}"
    bin_dir.mkpath
    (bin_dir/"terraform").write <<~SH
      #!/bin/sh
      if [ "$1" = "workspace" ] && [ "$2" = "show" ]; then
        echo default
        exit 0
      fi
      echo 'aws_s3_bucket.demo: Creation complete after 1s [id=test]'
      echo 'Apply complete! Resources: 1 added, 0 changed, 0 destroyed.'
    SH
    chmod 0755, bin_dir/"terraform"

    system "git", "init"
    system "git", "config", "user.email", "test@example.com"
    system "git", "config", "user.name", "Test User"
    (testpath/"main.tf").write "terraform {}\n"
    system "git", "add", "main.tf"
    system "git", "commit", "-m", "init"

    with_env("HOME" => testpath.to_s, "PATH" => path_env) do
      system bin/"tfjournal", "--", "terraform", "apply", "-auto-approve"
    end

    output = with_env("HOME" => testpath.to_s) do
      shell_output("#{bin}/tfjournal list --json")
    end
    assert_match '"program": "terraform"', output
    assert_match '"status": "success"', output
    assert_match '"add": 1', output
  end
end
