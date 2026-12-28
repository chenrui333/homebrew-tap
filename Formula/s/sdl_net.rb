class SdlNet < Formula
  desc "Sample cross-platform networking library"
  homepage "https://github.com/libsdl-org/SDL_net"
  url "https://www.libsdl.org/projects/SDL_net/release/SDL_net-1.2.8.tar.gz"
  sha256 "5f4a7a8bb884f793c278ac3f3713be41980c5eedccecff0260411347714facb4"
  license "Zlib"

  livecheck do
    skip "legacy version"
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 2
    manifest_sha256 "7095dc934672616263899d1a3b0135f94760668c706d7c4c9abb807e3f1d9847"
    sha256 cellar: :any, arm64_tahoe:   "912b5eed7bafee5028e2983f02c164b51f1ea29bd3ebd6c1f541d822de729ade"
    sha256 cellar: :any, arm64_sequoia: "889f573de6315b3e42d64787e1962b02aa155d8248c22c0ec2563e440f421292"
    sha256 cellar: :any, arm64_linux:   "675c42e934f4b2620953f30d7ad093ecc6cd1b6783872ff591cacd2874add96c"
    sha256 cellar: :any, x86_64_linux:  "2a1deb9329b6517adc7f5be8ba47bfb7fbd5b43474421c0cc6d3e48f354314e1"
  end

  depends_on "pkgconf" => :build
  depends_on "sdl12-compat"

  deny_network_access!

  def install
    args = ["--disable-sdltest"]
    # The bundled config.guess predates arm64 Linux.
    args << "--build=aarch64-unknown-linux-gnu" if OS.linux? && Hardware::CPU.arm?

    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include "SDL_net.h"
      #undef main

      int main(void) {
        const SDL_version *v = SDLNet_Linked_Version();
        printf("SDL_net %d.%d.%d\\n", v->major, v->minor, v->patch);
        if (SDLNet_Init() != 0) {
          fprintf(stderr, "SDLNet_Init: %s\\n", SDLNet_GetError());
          return 1;
        }
        IPaddress ip;
        if (SDLNet_ResolveHost(&ip, NULL, 4242) != 0) return 1;
        printf("%u\\n", SDLNet_Read16(&ip.port));
        SDLNet_Quit();
        return 0;
      }
    C

    system ENV.cc, "test.c", "-I#{include}/SDL", "-I#{formula_opt_include("sdl12-compat")}/SDL",
                   "-L#{lib}", "-lSDL_net", "-L#{formula_opt_lib("sdl12-compat")}", "-lSDL", "-o", "test"
    assert_equal "SDL_net #{version}\n4242\n", shell_output("./test")
  end
end
