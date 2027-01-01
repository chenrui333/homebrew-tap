class Kido < Formula
  desc "Run macOS command-line tools in small Darwin virtual machines"
  homepage "https://kido.sh/"
  url "https://github.com/kido-sh/kido/archive/refs/tags/v0.9.0.tar.gz"
  sha256 "3a77d04d08654378e1680629d6da8c4200b7ac7231e08c4c9d69675fa5c8e139"
  license "Apache-2.0"
  head "https://github.com/kido-sh/kido.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "53e56c3a9d1083afd2247d1b10b63fd828abd1d5c731641445d2fe66feda16dd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "152a50568a1c89133e7e80a251baba4ae4de7dd12ec0ac85013a3f0ac98b4f40"
    sha256 cellar: :any,                 arm64_linux: "3e75f073f0b450acf3eaa2c69323dcbb66c9621b77ae862934a637ab574d4f34"
  end

  depends_on "go" => :build
  depends_on "rust" => :build
  depends_on arch: :arm64

  on_macos do
    # The VMM uses the vmnet network APIs introduced in the macOS 26 SDK.
    depends_on macos: :tahoe
  end

  on_linux do
    depends_on "vulkan-headers" => :build
  end

  deny_network_access!

  def fetch
    system "go", "mod", "download"
    system "cargo", "fetch", *std_cargo_fetch_args, "--manifest-path", "vmm-linux/Cargo.toml"
  end

  def install
    if OS.mac?
      ENV["CARGO_NET_OFFLINE"] = "true"
      # The upstream sign target applies the Virtualization and Hypervisor framework entitlements.
      # The Linux guest agents need Rust's musl targets, which Homebrew's Rust does not ship.
      system "make", "sign", "VERSION=#{version}", "BUILD_LINUX_AGENTS=no"
      (libexec/"kido").install "bin/kido-vmm", "bin/kido-vmm-hvf"
    else
      system "make", "bin/kido", "bin/kido-d", "bin/kido-agent", "VERSION=#{version}"
      # Build the VMM for Homebrew's native GNU/Linux target rather than upstream's portable musl target.
      system "cargo", "install", *std_cargo_args(path: "vmm-linux", root: buildpath/"vmm-install")
      system "make", "-C", "vmm-linux/kido-probe"
      (libexec/"kido").install "vmm-install/bin/kido-vmm", "vmm-linux/kido-probe/kido-probe"
    end

    bin.install "bin/kido", "bin/kido-d"
    (libexec/"kido").install "bin/kido-agent"
    generate_completions_from_executable(bin/"kido", "completion")
  end

  def caveats
    <<~EOS
      Run `kido setup` to download the guest image before starting a VM.
      On Linux, the native backend requires access to /dev/kvm.
      Linux guest agents are not included; pass one to `kido import-oci` with `--agent`.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kido --version")
    assert_match version.to_s, shell_output("#{bin}/kido-d --version")

    ENV["KIDO_HOME"] = testpath/"kido"
    # Exercise the local image store without downloading or booting a guest.
    %w[disk.img kernel initrd.cpio].each { |name| (testpath/name).write("fixture\n") }
    uuid = "11111111-1111-4111-8111-111111111111"
    system bin/"kido", "image", "import", "--uuid", uuid, testpath, "brew-test:latest"
    output = shell_output("#{bin}/kido images brew-test:latest")
    assert_match(/REPOSITORY\s+TAG\s+TARGET\s+IMAGE ID/, output)
    assert_match(%r{^brew-test\s+latest\s+darwin/arm64\s+[0-9a-f]{12}\b}, output)

    assert_path_exists libexec/"kido/kido-agent"
    vmm = libexec/"kido/kido-vmm"
    assert_predicate vmm, :executable?
    if OS.mac?
      { vmm => "virtualization", libexec/"kido/kido-vmm-hvf" => "hypervisor" }.each do |helper, entitlement|
        system "codesign", "--verify", "--strict", helper
        output = shell_output("codesign --display --entitlements - #{helper} 2>/dev/null")
        assert_match "com.apple.security.#{entitlement}", output
      end
    else
      assert_predicate libexec/"kido/kido-probe", :executable?
    end
  end
end
