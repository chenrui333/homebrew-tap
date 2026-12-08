class Happy < Formula
  desc "Mobile and Web client for Claude Code and Codex"
  homepage "https://happy.engineering"
  url "https://registry.npmjs.org/happy/-/happy-1.2.8.tgz"
  sha256 "2e5177802c363c49d43db0045adff21f4120e366325a17b465d4c4da20ea22ef"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "1e3258c780461e17698567706a6ba64d191c82acb15cf9cad952a339b0b7f974"
    sha256               arm64_tahoe:   "6786da74ddddb11794535475ae675673a80c12628a0e4141de3e795e8ca61f3d"
    sha256               arm64_sequoia: "6786da74ddddb11794535475ae675673a80c12628a0e4141de3e795e8ca61f3d"
    sha256 cellar: :any, arm64_linux:   "a1373a4688b931f5940762296ba52156528df350656e064902874e288fceaeec"
    sha256 cellar: :any, x86_64_linux:  "bc5293d8e7253d4e7735afcaae48b033ca5c507b3f1a5486766f04311205d69a"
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
