class Dogwood < Formula
  desc "Check, format, and replay Dogwood policies"
  homepage "https://github.com/dogwood-policy/dogwood"
  # The published CLI crate includes Cargo.lock, unlike the GitHub archive.
  url "https://static.crates.io/crates/dogwood-cli/dogwood-cli-1.2.1.crate"
  sha256 "a493b57d2c72d66ae72c84ba2bc818aa69c5032f852647046c8ca7b22a7ee6b4"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b77dcc69dde3f92fedcdd3e7c901a8edf1d2aa34cd92b9a1bc772c53cbe2932a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6e3a9d32b84f5f96970eb254ee4a6dd91a04caa95e6ab9eb986eb53706247345"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "09a058a8f4ee086c38c7a54783db70ba353854c0531cd702d3aa893350441d14"
    sha256 cellar: :any,                 arm64_linux:   "a44120ac9eb38dbd967607cedb404d773b6ea16146f077e0ac4129824a4db72c"
    sha256 cellar: :any,                 x86_64_linux:  "f6c481220411916df51b975e4bd063e58df8095402b986c859225bd7935d7980"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dogwood --version")

    (testpath/"policy.dw").write "permit (principal, action, resource) when { true };"
    assert_equal <<~EOS, shell_output("#{bin}/dogwood format policy.dw")
      permit (principal, action, resource)
      when { true };
    EOS
  end
end
