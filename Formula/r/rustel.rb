class Rustel < Formula
  desc "Terminal live coding studio for the Strudel music pattern language"
  homepage "https://github.com/tzfm/rustel"
  url "https://github.com/tzfm/rustel/archive/refs/tags/v0.1.12.tar.gz"
  sha256 "73428b1e3bb464eadff262dcf903847e3ee3a6d934d27ac1c17358080822d42c"
  license "AGPL-3.0-or-later"
  head "https://github.com/tzfm/rustel.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "020669eae23d3704939242d6c78d3b6ecc9f5a1738069fa4258578997588b7ba"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a54220cd54b5226ec87811c96f754f058a61d0f7e168b82c617d8971f5becd4f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f64d7ea219bd98c9f18caa621e7dbda7f006e955d3618fd354c0448b511d53d7"
    sha256 cellar: :any,                 arm64_linux:   "3b7e615a9558a64f7dd7d5df8da58019a20c4dfc741422a61a876c92ac693fb2"
    sha256 cellar: :any,                 x86_64_linux:  "b5fca8550e6df092b751099eba7ac89c7770f53869d07820a23fc315d2dd53d3"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "alsa-lib"
    depends_on "dbus"
    depends_on "systemd" # for libudev
  end

  on_intel do
    depends_on "nasm" => :build
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/cli")
    generate_completions_from_executable(bin/"rustel", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rustel --version")

    output = shell_output("#{bin}/rustel query -e 'note(\"c e\")' --end 1/1 --json")
    assert_equal %w[c e], JSON.parse(output).fetch("haps").map { |hap| hap.fetch("value").fetch("note") }
  end
end
