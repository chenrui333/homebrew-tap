class Distill < Formula
  desc "Compress large CLI outputs into concise answers for LLMs"
  homepage "https://github.com/samuelfaj/distill"
  url "https://github.com/samuelfaj/distill/archive/refs/tags/v1.5.2.tar.gz"
  sha256 "f9ca6e593fdfd2da461a9cfd58a2ef03fcdeab8199ac15b6b5256118c6d25790"
  license "MIT"

  # Version 2 is a different program, a coding agent.
  livecheck do
    url :stable
    regex(/^v?(1(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c2c0a2ed3ca7809fe377e46babe5c75e4e5a80ee2c7ec553563dcbf1c1c36694"
    sha256 cellar: :any_skip_relocation, all: "01a9d6c3837c489acb54ddfc3b9ad61082df911aeb56db52486056a0b5987533"
  end

  depends_on "bun" => :build
  depends_on "node"

  deny_network_access!

  def fetch
    # Upstream's bun.lock is out of date, but its package-lock.json is not.
    system "npm", "ci", "--ignore-scripts"
  end

  def install
    bun = formula_opt_bin("homebrew/core/bun")/"bun"
    node = formula_opt_bin("node")/"node"

    system bun, "build", "src/cli.ts", "--outfile", "distill.mjs", "--target=node"

    libexec.install "distill.mjs"
    (bin/"distill").write <<~SH
      #!/bin/bash
      exec "#{node}" "#{libexec}/distill.mjs" "$@"
    SH
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/distill --version")

    ENV["XDG_CONFIG_HOME"] = testpath
    assert_equal "provider=external\n", shell_output("#{bin}/distill config provider external")
    assert_equal "external\n", shell_output("#{bin}/distill config provider")
    assert_equal "external", JSON.parse((testpath/"distill/config.json").read).fetch("provider")
  end
end
