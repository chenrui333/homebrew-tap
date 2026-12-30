class Rustel < Formula
  desc "Terminal live coding studio for the Strudel music pattern language"
  homepage "https://github.com/tzfm/rustel"
  url "https://github.com/tzfm/rustel/archive/refs/tags/v0.1.14.tar.gz"
  sha256 "98bccaed201ad484d8b5ba7f45844601ec0e78d1e539a82ace3b725f793cedff"
  license "AGPL-3.0-or-later"
  head "https://github.com/tzfm/rustel.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "22accd163f4843caa54033cce39ac451d205734b68fbf64dae5ce3eaf2fb976a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a68c777b10492c2ada93e5200ca7e541dcea3d16fc2ef287b74372e6fe443b35"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "47212e0b75e3bc5c9b30db6eb05550ce331d494efa285b33468d81e07857dfff"
    sha256 cellar: :any,                 arm64_linux:   "f00fbcd96d83126bd54ac6a17594eafb0a3910fdef857cc588da761b48727f4c"
    sha256 cellar: :any,                 x86_64_linux:  "b9e482e5c26b6331fd075251a735f0abe322f861774f26108269f35751ee80fd"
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
