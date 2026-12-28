class SdlTtf < Formula
  desc "Library for using TrueType fonts in SDL applications"
  homepage "https://github.com/libsdl-org/SDL_ttf"
  url "https://www.libsdl.org/projects/SDL_ttf/release/SDL_ttf-2.0.11.tar.gz"
  sha256 "724cd895ecf4da319a3ef164892b72078bd92632a5d812111261cde248ebcdb7"
  license "Zlib"

  livecheck do
    skip "legacy version"
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 2
    manifest_sha256 "d37c044a917eadd1323cc38198a41444d7a8f87b75cb156c523f4c3d1d469c46"
    sha256 cellar: :any, arm64_tahoe:   "544b2c57316bcddb13a57aa7a89f91978ea6630f4605ff095333153781643925"
    sha256 cellar: :any, arm64_sequoia: "790da040e7aed466e260b2bb66050e89ab6177148548aa5f36d6fd4bdb39f3f7"
    sha256 cellar: :any, arm64_linux:   "e520a1ce20d989b7ac8c97c7133103dea763f1ef5fe3a507e64d017e745445b6"
    sha256 cellar: :any, x86_64_linux:  "84366f344ca65a50b90ae71f221a55ac8b5474bafc832a06e3f5be7d17f970d6"
  end

  depends_on "pkgconf" => :build
  depends_on "freetype"
  depends_on "sdl12-compat"

  # Fix broken TTF_RenderGlyph_Shaded()
  # https://bugzilla.libsdl.org/show_bug.cgi?id=1433
  patch do
    url "https://gist.githubusercontent.com/tomyun/a8d2193b6e18218217c4/raw/8292c48e751c6a9939db89553d01445d801420dd/sdl_ttf-fix-1433.diff"
    sha256 "4c2e38bb764a23bc48ae917b3abf60afa0dc67f8700e7682901bf9b03c15be5f"
  end

  deny_network_access!

  def install
    ENV.append "LDFLAGS", "-liconv" if OS.mac?
    inreplace "SDL_ttf.pc.in", "@prefix@", HOMEBREW_PREFIX

    system "./autogen.sh" if build.head?
    args = ["--disable-sdltest"]
    # The bundled config.guess predates arm64 Linux.
    args << "--build=aarch64-unknown-linux-gnu" if OS.linux? && Hardware::CPU.arm?

    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include "SDL_ttf.h"
      #undef main

      int main(void) {
        const SDL_version *v = TTF_Linked_Version();
        printf("SDL_ttf %d.%d.%d\\n", v->major, v->minor, v->patch);
        if (TTF_Init() != 0) {
          fprintf(stderr, "TTF_Init: %s\\n", TTF_GetError());
          return 1;
        }
        if (TTF_OpenFont("missing.ttf", 12) != NULL) return 1;
        TTF_Quit();
        return 0;
      }
    C

    system ENV.cc, "test.c", "-I#{include}/SDL", "-I#{formula_opt_include("sdl12-compat")}/SDL",
                   "-L#{lib}", "-lSDL_ttf", "-L#{formula_opt_lib("sdl12-compat")}", "-lSDL", "-o", "test"
    assert_equal "SDL_ttf #{version}\n", shell_output("./test")
  end
end
