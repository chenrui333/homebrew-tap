class Swpui < Formula
  desc "Interactive search and replacement preview"
  homepage "https://github.com/beeb/swpui"
  url "https://github.com/beeb/swpui/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "9f200ac9ca5cdab0a0fcf2aafd2ce700b31dfaede5f0bf44c44c249dd1b6eef8"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/beeb/swpui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4cadb626b4c7732b784906e378b7e538727318e031572de890dcbd79b8874adc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "cf0aea98fcc1fdf284e9c83824eca56521d37cc338eb492bafaf4f2a169cf843"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e87c1e97b9cd5738ec653d61f3a72077d7e23ec9d8a7a95b57653433d7c2e7b9"
    sha256 cellar: :any,                 arm64_linux:   "7334e655f802e1d7aee4321ad2c1273cc42ed0db856d1354b8f8d3e6cfcbd6b7"
    sha256 cellar: :any,                 x86_64_linux:  "2d69a28bcda78606074026cf64d633140f8eddd4e3139b4e5ba3249f78d8c4e8"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # TODO: Upstream does not expose a version command.
    # FIXME: Replace the startup error check when upstream adds a headless preview mode.
    (testpath/"swpui.log").mkpath
    output = shell_output("DEBUG=1 #{bin}/swp 2>&1", 1)
    assert_match "Is a directory", output
    assert_predicate testpath/"swpui.log", :directory?
  end
end
