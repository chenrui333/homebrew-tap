class Pikpaktui < Formula
  desc "TUI and CLI client for PikPak cloud storage"
  homepage "https://github.com/Bengerthelorf/pikpaktui"
  url "https://github.com/Bengerthelorf/pikpaktui/archive/refs/tags/v0.0.72.tar.gz"
  sha256 "8f34e3f7a2c20552ca09e63da49a334ea966fa8557a3d510c47f076816d92e1a"
  license "Apache-2.0"
  head "https://github.com/Bengerthelorf/pikpaktui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3107e8924f1130324f6560378c1c760bd02a9ee3841bdd061e56adb137c2cd25"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d51b0ad35d934643dce00fac5ad9dbdedcc2196b3fbd70b79a6d67ba833d7fac"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "667f8a4259e4b851dcedacaad1518012cbd9b32ca8b3051fe5d823b36c9efb98"
    sha256 cellar: :any,                 arm64_linux:   "86da6cd2348c97dd4d6eaaa76e44bb4ea6e8662f5e7a15b94a9500f3e513ece1"
    sha256 cellar: :any,                 x86_64_linux:  "80a51d194d153e540fc9232623ee4123a416f706856e6024563d183753fadc5f"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"pikpaktui", "completions", "zsh", shells: [:zsh])
  end

  test do
    # Disable the background GitHub release check (documented `update_check` setting)
    (testpath/".config/pikpaktui/config.toml").write <<~TOML
      update_check = "off"
    TOML

    assert_match version.to_s, shell_output("#{bin}/pikpaktui --version")

    output = shell_output("#{bin}/pikpaktui ls / 2>&1", 1)
    assert_match "Run `pikpaktui` (TUI) to login first", output
  end
end
