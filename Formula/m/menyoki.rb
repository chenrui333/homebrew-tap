class Menyoki < Formula
  desc "Take screenshots and screencasts and process images"
  homepage "https://menyoki.cli.rs"
  url "https://github.com/orhun/menyoki/archive/refs/tags/v1.8.0.tar.gz"
  sha256 "f1a57124965ffb14fda985fa6dfb430538bbad83347f09ca2a207756a0687996"
  license all_of: [
    "GPL-3.0-only",
    "AGPL-3.0-or-later", # gifski
    "LGPL-3.0-only", # wayland-protocols-hyprland, on Linux
    "LGPL-3.0-or-later", # ansi_colours
  ]
  revision 1
  head "https://github.com/orhun/menyoki.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "cb1c67df15f1d2cae9b6165b424e2206546b1170ed319b8edf22b5f0840322a0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c4271c7d07e6104626ce6d3ac98455ee5d8a05abed23d23e56bf0757e2165ad8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "90f528ef50f14fc9d2b89f533e2559d03ad2050e61f3e473b15df3683896e3b8"
    sha256 cellar: :any,                 arm64_linux:   "bf9f874f0b0d4f3f57ff143c0eb6605e054f5fdb8d4a627216cc61d7fab09360"
    sha256 cellar: :any,                 x86_64_linux:  "52a0a185ce22753aeb0498d5b3552859b3071e47c9ad875187dc84249721a745"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "libx11"
    depends_on "libxrandr"
  end

  # The gifski crate has no license file.
  resource "gifski-license" do
    url "https://raw.githubusercontent.com/ImageOptim/gifski/1060eab4500a20f27e2fa3ab7e85473d0e921cbd/LICENSE"
    sha256 "4e2b565ed4c9537443eb92a10d745a6f8aeb75fa086fd7b955bb52e2cde48a4d"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    man1.install "man/menyoki.1"
    man5.install "man/menyoki.conf.5"
    bash_completion.install "completions/menyoki.bash" => "menyoki"
    fish_completion.install "completions/menyoki.fish"
    zsh_completion.install "completions/menyoki.zsh" => "_menyoki"

    # These libraries are linked into the binary, so their licenses have to come with it.
    crate_version = File.read("Cargo.lock")[/^name = "ansi_colours"\nversion = "([^"]+)"/, 1]
    terms = Pathname(ENV.fetch("CARGO_HOME")).glob("registry/src/*/ansi_colours-#{crate_version}/LICENSE").first
    odie "ansi_colours license not found" if terms.nil?
    (doc/"licenses/ansi_colours").mkpath
    cp terms, doc/"licenses/ansi_colours"
    resource("gifski-license").stage { (doc/"licenses/gifski").install "LICENSE" }
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/menyoki --version")

    (testpath/"in.ppm").write <<~EOS
      P3
      2 2
      255
      255 0 0  0 255 0
      0 0 255  255 255 255
    EOS
    system bin/"menyoki", "edit", "in.ppm", "--convert", "--resize", "4x3", "png", "save", "out.png"
    system bin/"menyoki", "analyze", "out.png", "save", "report.txt"
    report = (testpath/"report.txt").read
    assert_match(/Format:\s+PNG/, report)
    assert_match "Dimensions: 4x3px", report
  end
end
