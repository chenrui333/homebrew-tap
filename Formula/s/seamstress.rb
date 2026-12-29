class Seamstress < Formula
  desc "Art engine and batteries-included Lua runtime"
  homepage "https://github.com/robbielyman/seamstress"
  url "https://github.com/robbielyman/seamstress/archive/refs/tags/v2.0.0-alpha+build.250109.tar.gz"
  version "2.0.0"
  sha256 "e61cda863afbf5c1555bbee35cdc5a3f0f8b1235451af2ac5a3a6e680eba4e02"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 2
    manifest_sha256 "be635a56216c47cfda4781bbcb30aae9a109d33be4395dfb9dfe591dcc096c37"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "bd168a5fbb86ca81f8ca6dce9cf79cb0c21c78e9f0ac1a7570e82ac549cd7481"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "28900989698fe3789dca19a697ee50062e15ab48ceb6fcdf1f6201ebb9c28ea9"
  end

  depends_on "zig@0.13" => :build

  deny_network_access!

  def fetch
    configure_zig_sdk
    system "zig", "build", "--fetch"
  end

  def install
    configure_zig_sdk
    system "zig", "build", *std_zig_args(release_mode: :safe)
  end

  def configure_zig_sdk
    on_macos do
      developer_dir = buildpath/"CommandLineTools"
      (developer_dir/"SDKs").mkpath
      (developer_dir/"usr").make_symlink "#{MacOS::CLT::PKG_PATH}/usr" unless (developer_dir/"usr").exist?
      ENV["DEVELOPER_DIR"] = developer_dir.to_s
      ENV["HOMEBREW_DEVELOPER_DIR"] = developer_dir.to_s
    end
  end

  test do
    # error enabling logging! FileNotFound\nlogging disabled!
    return if OS.linux? && ENV["HOMEBREW_GITHUB_ACTIONS"]

    assert_match "seamstress version: #{version}", shell_output("#{bin}/seamstress --version 2>&1")

    # `seamstress --test` needs busted built for Lua 5.4, but Homebrew's busted now targets Lua 5.5.
    (testpath/"test.lua").write <<~LUA
      print("seamstress-ok " .. _VERSION)
      os.exit(0)
    LUA
    assert_match "seamstress-ok Lua 5.4", shell_output("#{bin}/seamstress test.lua 2>&1")
  end
end
