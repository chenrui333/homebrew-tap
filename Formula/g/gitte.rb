class Gitte < Formula
  desc "GTK4/libadwaita Git client for the GNOME desktop written in Rust"
  homepage "https://codeberg.org/ckruse/Gitte"
  url "https://codeberg.org/ckruse/Gitte/archive/0.12.0.tar.gz"
  sha256 "99d83d5e76c9a2d9abbf9add39b69b486c9ed90b1b72b20c10594bbb61f5028c"
  license all_of: [
    "AGPL-3.0-or-later",
    "GPL-3.0-or-later", # two icons from GNOME Builder
  ]
  head "https://codeberg.org/ckruse/Gitte.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "93959de84bb7f9a9b8a04c3d726293d462ee4a4c1717628dd6a97b3c0f3fcf54"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "ee67689c81e73cd3ac13fe3bccacb5c69b5154c5ab6328a9e88b51ffdad43615"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "49b5a65f7c55f5eeeae0a96aa7f36489c4dc5425fced56df6f0d309fb87337b2"
    sha256 cellar: :any,                 arm64_linux:   "b146012ce2815290853ec1bd745b74fc4e11e48fc64831a38ea37c76ee154942"
    sha256 cellar: :any,                 x86_64_linux:  "67c24cede9cfe227f1e79e047ebfa7894ae88f2a831bbbc078eca935bfa7df56"
  end

  depends_on "desktop-file-utils" => :build
  depends_on "gettext" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "cairo"
  depends_on "gdk-pixbuf"
  depends_on "glib"
  depends_on "graphene"
  depends_on "gtk4"
  depends_on "harfbuzz"
  depends_on "libadwaita"
  depends_on "libgit2" # libgit2-sys 0.19 needs libgit2 2.0
  depends_on "pango"
  depends_on "xz"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"
    # Work around superenv breaking aws-lc-sys `-O0` needed to build CPU Jitter RNG
    ENV["AWS_LC_SYS_NO_JITTER_ENTROPY"] = "1"

    system "meson", "setup", "builddir", "-Dcargo-home=#{ENV.fetch("CARGO_HOME")}", *std_meson_args
    system "meson", "compile", "-C", "builddir"
    system "meson", "install", "-C", "builddir"

    compiled_schema = share/"glib-2.0/schemas/gschemas.compiled"
    rm compiled_schema if compiled_schema.exist?
  end

  test do
    require "utils/linkage"

    assert_path_exists bin/"gitte"
    assert_predicate bin/"gitte", :executable?

    library = formula_opt_lib("libgit2")/shared_library("libgit2")
    assert Utils.binary_linked_to_library?(bin/"gitte", library),
           "No linkage with libgit2! Cargo is likely using a vendored version."
  end
end
