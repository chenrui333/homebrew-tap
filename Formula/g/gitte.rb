class Gitte < Formula
  desc "GTK4/libadwaita Git client for the GNOME desktop written in Rust"
  homepage "https://codeberg.org/ckruse/Gitte"
  url "https://codeberg.org/ckruse/Gitte/archive/0.11.1.tar.gz"
  sha256 "da2072f7c0626e10573d4cc9c5661b9ef55b0d50283263f90191b15f036908ca"
  license "GPL-3.0-or-later"
  revision 1
  head "https://codeberg.org/ckruse/Gitte.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "369ff01da7a45ea0cc3dedbb179a22ebde86ff184239a75bbf3de688af7b8061"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7e3ddcc70b93491a13c09af25c985ed1a9f99acdda1da742afe32324c4cee47c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f33b6540bb12d3eefb21c56bedd92909e785c75fdd1ca3c7c4fe2e3ffb020a01"
    sha256 cellar: :any,                 arm64_linux:   "10c9f9c9ebf619efda79c7d1f2573352ee01c0d3b6e8818662cea9fb13b2a2d0"
    sha256 cellar: :any,                 x86_64_linux:  "bc6c728753de44752609be1f89854fb0a26d66e9266c48a94352fa9f5ff36fd1"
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
  depends_on "libgit2@1.9" # libgit2-sys 0.18 needs libgit2 1.9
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

    library = formula_opt_lib("libgit2@1.9")/shared_library("libgit2")
    assert Utils.binary_linked_to_library?(bin/"gitte", library),
           "No linkage with libgit2! Cargo is likely using a vendored version."
  end
end
