class GitVain < Formula
  desc "Vanity git"
  homepage "https://github.com/will/git-vain"
  url "https://github.com/will/git-vain/archive/cafe5851b19c421193617112ee50e68f04863f38.tar.gz"
  version "0.0.0-unstable" # unstable
  sha256 "e8caad399e02cbee57a019d6d939142130e9fa85af881ea83cf9f865dcd29f57"
  license "AGPL-3.0-or-later"
  revision 2

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "612fb79a2b64a57ed699a9dd8cd2e3fe8ca92ed1c20c58f49148485bc6e100aa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "53151127176838980373466f74591f3c758cd0be015e7159b331b57bfc29fd66"
  end

  depends_on "chenrui333/tap/zig@0.13" => :build
  depends_on "pkgconf" => :build
  depends_on arch: :arm64 # rpath issue for intel build
  depends_on "libgit2@1.9"
  depends_on :macos # linux build is crashing, see https://github.com/chenrui333/homebrew-tap/pull/62/#issuecomment-2617948916

  deny_network_access!

  def install
    inreplace "build.zig", "    b.installArtifact(exe);",
              "    exe.headerpad_max_install_names = true;\n    b.installArtifact(exe);"

    if OS.mac?
      # Use Zig's bundled Darwin libraries instead of incompatible SDK stubs.
      developer_dir = buildpath/"CommandLineTools"
      (developer_dir/"SDKs").mkpath
      (developer_dir/"usr").make_symlink "#{MacOS::CLT::PKG_PATH}/usr"
      ENV["DEVELOPER_DIR"] = developer_dir.to_s
    end

    # Fix illegal instruction errors when using bottles on older CPUs.
    # https://github.com/Homebrew/homebrew-core/issues/92282
    cpu = case Hardware.oldest_cpu
    when :arm_vortex_tempest then "apple_m1" # See `zig targets`.
    else Hardware.oldest_cpu
    end

    args = %W[
      --prefix #{prefix}
      -Doptimize=ReleaseSafe
    ]

    args << "-Dcpu=#{cpu}" if build.bottle?

    system "zig", "build", *args
  end

  test do
    system "git", "init"
    system "git", "commit", "--allow-empty", "-m", "test"
    assert_match("found", shell_output("#{bin}/git-vain 2>&1"))

    commit_sha = shell_output("git rev-parse HEAD").chomp
    output = shell_output("#{bin}/git-vain #{commit_sha} 2>&1")
    # Strip ANSI escape codes like "\x1b[1;4m" or "\x1b[0m"
    stripped = output.gsub(/\x1b\[[0-9;]*m/, "")
    # git-vain prints each byte of the ID without a leading zero.
    printed_sha = commit_sha.scan(/../).map { |byte| byte.delete_prefix("0") }.join
    assert_match "already at target: #{printed_sha}\n", stripped
  end
end
