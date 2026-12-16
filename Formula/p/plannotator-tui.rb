class PlannotatorTui < Formula
  desc "Annotate Markdown in the terminal and send feedback to coding agents"
  homepage "https://github.com/plannotator/plannotator-tui"
  url "https://github.com/plannotator/plannotator-tui/archive/refs/tags/v0.24.0.tar.gz"
  sha256 "d1d3231a4c3cc6a44a0aeacdb8742a5697bc77e0fd8338edb91272d7baac0511"
  license "MIT"
  head "https://github.com/plannotator/plannotator-tui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7a98ba29369987b761e7e852bf40b03a9312a6e3cdcf350ffd457eb6a41f0586"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "790b10d1a84422ff7ea24c12c108c0ad7df7a762857e91e2ea6b2fcc351315e9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4d9789f777bc79d5432a2cf4743e41b87fbaa51f7237587c8e479716dabfc5e3"
    sha256 cellar: :any,                 arm64_linux:   "9cc83f5973b77834c06bbb23734834a1db06d61472f40efd70c19ffdeb824ef8"
    sha256 cellar: :any,                 x86_64_linux:  "9e51ad0b278f73ec6262d44e578697eb560c45b678d7edd6223424967941200a"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/plannotator-tui")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/plannotator-tui --version")

    (testpath/"plan.md").write <<~MARKDOWN
      # Release plan

      Ship the source package.
    MARKDOWN
    system bin/"plannotator-tui", "--annotate", "plan.md", "source package", "Check the license"
    output = shell_output("#{bin}/plannotator-tui --export plan.md")
    assert_match "Check the license", output
    assert_match "source package", output
  end
end
