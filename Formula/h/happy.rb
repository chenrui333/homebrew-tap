class Happy < Formula
  desc "Mobile and Web client for Claude Code and Codex"
  homepage "https://happy.engineering"
  url "https://registry.npmjs.org/happy/-/happy-1.2.10.tgz"
  sha256 "9e04ab088aa02a7a52196048d10bd0d02411dd37e02f6e60b407a2a107f6896f"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "76bf2401ca850586eceef1552e2060c1c5fe95dd6f6d4cc640ae4ff39d758ee8"
    sha256               arm64_tahoe:   "0d76ccda8b1060552d80369864a38b5fbc90017fd9f2a1f599e91a3362a17cd2"
    sha256               arm64_sequoia: "03fa4fdc9087c449579f45a25c11da224672737d17fdf8f3bef29ef3bff9af9f"
    sha256 cellar: :any, arm64_linux:   "2664748084d17ed7dc47710aaa0c0f10bbff4d319947e7184cd384e621b62329"
    sha256 cellar: :any, x86_64_linux:  "3be64f3b7ecba6afb67b38ebe877b3dfa8ba4f0bccdb0d2880ea1468068760ff"
  end

  depends_on "node"
  depends_on "pcre2"

  on_linux do
    depends_on "patchelf" => :build
  end

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    system "npm", "install", "--offline", *std_npm_args

    node_modules = libexec/"lib/node_modules/happy/node_modules"
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    keep = %W[sharp-#{os}-#{arch} sharp-libvips-#{os}-#{arch}]
    node_modules.glob("@img/sharp-*").each do |dir|
      rm_r(dir) unless keep.include?(dir.basename.to_s)
    end

    pi_tui_native = node_modules/"@earendil-works/pi-tui/native"
    pi_tui_native.each_child { |dir| rm_r(dir) if dir.basename.to_s != os }
    prebuilds = pi_tui_native/os/"prebuilds"
    prebuilds.each_child { |dir| rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}" } if prebuilds.exist?

    if OS.linux?
      node_modules.glob("@libsql/linux-*-musl").each { |dir| rm_r(dir) }
      node_modules.glob("@ff-labs/fff-bin-linux-*-musl").each { |dir| rm_r(dir) }

      libvips = (node_modules/"@img/sharp-libvips-#{os}-#{arch}/lib").glob("libvips-cpp.so.*").first
      needed = Utils.safe_popen_read("patchelf", "--print-needed", libvips).lines.map(&:chomp)
      system "patchelf", "--replace-needed", "libc.so", "libc.so.6", libvips if needed.include?("libc.so")
    end

    if OS.linux?
      sandbox_runtime = libexec/"lib/node_modules/happy/node_modules/@anthropic-ai/sandbox-runtime"
      unused_arch = Hardware::CPU.arm? ? "x64" : "arm64"
      rm_r [
        sandbox_runtime/"dist/vendor/seccomp/#{unused_arch}",
        sandbox_runtime/"vendor/seccomp/#{unused_arch}",
      ].select(&:exist?)
    end

    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match "\"version\": \"#{version}\"", (libexec/"lib/node_modules/happy/package.json").read

    with_env(HAPPY_HOME_DIR: testpath/".happy") do
      output = shell_output("#{bin}/happy doctor 2>&1")
      assert_match "Happy CLI Version: #{version}", output
      assert_match "Doctor diagnosis complete!", output
    end
  end
end
