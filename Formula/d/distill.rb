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
    sha256 cellar: :any_skip_relocation, all: "fd4c8ab38d3b85c0e9abeab4c3745b0ed29bc0e065481b9424ffe355c927c3a7"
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
