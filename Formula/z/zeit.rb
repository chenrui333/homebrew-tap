class Zeit < Formula
  desc "Command-line tool for tracking time spent on tasks and projects"
  homepage "https://github.com/mrusme/zeit"
  url "https://github.com/mrusme/zeit/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "1c9bf93f9ba1a647ce9f32f04460d5ce12bbfee0ef1d1ed026d557f3dddbed5c"
  # SEGV License 1.1: https://github.com/mrusme/zeit/blob/v1.1.0/LICENSE
  # Everyone who receives zeit must also receive the license, and it must be displayed prominently.
  license :cannot_represent
  head "https://github.com/mrusme/zeit.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "bd014d2d65e9f8bd63418b9b98231844364b6d794a4584c8a5df09fd8a59b327"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "3c878012fa104a45aa4a0178e3e48cadc9a6878e337fcc3f65bf4aaade623f97"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3c878012fa104a45aa4a0178e3e48cadc9a6878e337fcc3f65bf4aaade623f97"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "31536427045c3b8bdc52673e674be37d124cc4510adab32ff13ae901d8547c2b"
    sha256 cellar: :any,                 x86_64_linux:  "37066776efe9018973db04555d040523b4c5803770dccf1e1f68d65727841c10"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X xn--gckvb8fzb.com/zeit/runtime.Version=#{version}
      -X xn--gckvb8fzb.com/zeit/runtime.Commit=#{tap.user}
      -X xn--gckvb8fzb.com/zeit/runtime.Date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)
    prefix.install "LICENSE"

    generate_completions_from_executable(bin/"zeit", shell_parameter_format: :cobra)
  end

  def caveats
    <<~EOS
      zeit is distributed under the SEGV License 1.1, which is not an open source license.
      It excludes some organizations and sets conditions for everyone else. Using zeit
      means accepting it: #{opt_prefix}/LICENSE
    EOS
  end

  test do
    ENV["ZEIT_DATABASE"] = testpath/"db"

    assert_match version.to_s, shell_output("#{bin}/zeit --version")

    assert_match "Started tracking on homebrew/test",
                 shell_output("#{bin}/zeit start --project homebrew --task test")
    assert_match "Tracking on homebrew/test", shell_output(bin/"zeit")
    assert_match "Ended tracking", shell_output("#{bin}/zeit end")
    assert_match "Not tracking", shell_output(bin/"zeit")
  end
end
