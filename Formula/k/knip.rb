class Knip < Formula
  desc "Declutter your JavaScript & TypeScript projects"
  homepage "https://knip.dev/"
  url "https://registry.npmjs.org/knip/-/knip-6.58.0.tgz"
  sha256 "c80c7a2559243f8d0f20e27870e911b36c2add8f76ad28fe1400e9dd70f945cf"
  license "ISC"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "53b545fe4e3796601e439d0ec629585d8de7e376a9afb0974ff5934ed13c3143"
    sha256 cellar: :any,                 arm64_tahoe:   "cd27b907be53a8b18a2a9b446cd06d2d3d2bb15bc914c6549783d8d231477a42"
    sha256 cellar: :any,                 arm64_sequoia: "cd27b907be53a8b18a2a9b446cd06d2d3d2bb15bc914c6549783d8d231477a42"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "1be4bde9351bd2c28322af4ed8692b953078e8ee8be7d4c33accf0aad48e057f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "72c64791c17d749c42ab4c628c68a1b836184ededa3821230e6d0ab87868c78f"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    system "npm", "install", "--offline", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    (testpath/"package.json").write <<~JSON
      {
        "name": "my-project",
        "scripts": {
          "knip": "knip"
        }
      }
    JSON

    assert_match version.to_s, shell_output("#{bin}/knip --version")

    system bin/"knip", "--production"
  end
end
