class Poop < Formula
  desc "Performance Optimizer Observation Platform"
  homepage "https://github.com/andrewrk/poop"
  url "https://github.com/andrewrk/poop/archive/refs/tags/0.5.0.tar.gz"
  sha256 "b67d62c3583994fb262ccaf05094b215d3514d4d2935a25a3867dcab0cf89c93"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 2
    manifest_sha256 "4bad3709cf618ef862daa639ea344cab5ac571e697409590c57b0c15f4af195a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d339c26737005542a95e708e622951fea778871cf9e8f19fd88735ffd0ef6bb7"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "f97cff850ac65ea016616baacd08dfe23e5f6deb6530c0765cce0d102186dcf7"
  end

  depends_on "zig@0.13" => :build

  deny_network_access!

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
    assert_match "Compares the performance of the provided commands", shell_output("#{bin}/poop --help")

    output = shell_output("#{bin}/poop --not-a-real-option 2>&1", 1)
    assert_match "unrecognized argument: '--not-a-real-option'", output
  end
end
