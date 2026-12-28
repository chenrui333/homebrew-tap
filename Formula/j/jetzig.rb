class Jetzig < Formula
  desc "Web framework written in Zig"
  homepage "https://github.com/jetzig-framework/jetzig"
  url "https://github.com/jetzig-framework/jetzig/archive/refs/tags/v0.14.1.tar.gz"
  sha256 "e9b147b6fff693f382ec558d137639bb7b474b4cefe68e26724bc08ee1f8273d"
  license "MIT"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "56b1041572d629eeb313d82ce872593a54bdf398bbac18d7044601a3d7859500"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "aa0aa8e8ac730cf8509b7f1ede59fd75f7e7d2eae28e318a01d635b2bbf7f99d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "fefec4e14a756477e5a95b09b84628e6f217032b91dfe450fcec743b131993f1"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d3026a884035d054c33b269a5eb08f784a806732bd00328fbe6aa0a14422b891"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "171702f03ae840d206f53a7c16b1eae23a04a807e1ff6ee6da76658cabf2c0d3"
  end

  # This release targets Zig 0.14; newer Zig rejects its dependency manifests.
  depends_on "zig@0.14" => :build

  deny_network_access!

  def zig_env
    return {} unless OS.mac?

    # Select Zig's bundled libc stubs; SDK 26's arm64e-only stubs break Zig 0.14.
    developer_dir = formula_opt_prefix("zig@0.14").to_s
    { "DEVELOPER_DIR" => developer_dir, "HOMEBREW_DEVELOPER_DIR" => developer_dir }
  end

  def fetch
    ENV["ZIG_GLOBAL_CACHE_DIR"] = buildpath/"zig-cache"
    cd "cli" do
      with_env(zig_env) do
        system "zig", "build", "--fetch"
      end
    end

    # Zig 0.14 stores nested dependencies under named hashes, but their parents look up legacy hashes.
    cache = buildpath/"zig-cache/p"
    ln_s "N-V-__8AAAOLAACqscul40pNN-WUdWQuGSCOYnyXgKXRxOqz",
         cache/"1220aab1cba5e34a4d37e59475642e19208e627c9780a5d1c4eab3661994a2872ca0"
    ln_s "N-V-__8AAHOzAQBh8wB371GN1DXTl1mKs8Rdqj0sJea0U4P7",
         cache/"122061f30077ef518dd435d397598ab3c45daa3d2c25e6b45383fb94d0bd2c3af1af"
    ln_s "pg-0.0.0-AAAAADndBQDCVfY3_svxhenxusCtwVHlmcdmaxWRGzIn",
         cache/"1220c255f637fecbf185e9f1bac0adc151e599c7666b15911b3227b0cc89c993acdc"
    ln_s "zul-0.0.0-AAAAAB1CBwAz3vYuySVkzEk2y4cPRNnm6K7OFSv3K-Vk",
         cache/"122033def62ec92564cc4936cb870f44d9e6e8aece152bf72be564b1cac542638c76"
  end

  def install
    ENV["ZIG_GLOBAL_CACHE_DIR"] = buildpath/"zig-cache"

    cd "cli" do
      with_env(zig_env) do
        system "zig", "build", *std_zig_args(release_mode: :safe)
      end
    end
  end

  test do
    # test is not consistent
    # expected = if OS.mac? && MacOS.version < :sonoma
    #   "Error fetching from GitHub"
    # else
    #   "Unable to detect Jetzig project directory"
    # end
    # `update` runs `zig fetch` against GitHub; extra positional arguments are rejected before that.
    output = shell_output("#{bin}/jetzig update a b 2>&1", 1)
    assert_match "Expected at most 1 positional argument", output

    # currently it is hanging
    # pipe_output("#{bin}/jetzig init", "test\nbrewtest\n")

    # assert_path_exists testpath/"brewtest"
    # assert_match "const jetzig", (testpath/"brewtest/build.zig").read

    system bin/"jetzig", "--help"
  end
end
