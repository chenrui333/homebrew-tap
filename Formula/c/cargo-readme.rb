class CargoReadme < Formula
  desc "Generate README.md from docstrings"
  homepage "https://github.com/webern/cargo-readme"
  url "https://github.com/webern/cargo-readme/archive/refs/tags/v3.4.2.tar.gz"
  sha256 "1c5da6885431faecf795f75f14a73e06e8b81aa1db0be477e5b6aa429a7f16e3"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "fe5b9fce574c2b6461201935872c491f2fbb8431c129a1f49b61fbd9d75ade42"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "687444aafda1adad8de384d23af52c18a5efc02b9ebb558b19226ef437368eb9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "5f0842a010a7c732dfdc43a786ce4f7bbc6472a621059ed7110c52dcf7d78737"
    sha256 cellar: :any,                 arm64_linux:   "61f740043e127613f88db504a6a2c3ec8ea6d47a4a6036688f8a9148ab36e977"
    sha256 cellar: :any,                 x86_64_linux:  "d7b298fe587dacb603bd4468fed77df053e50fb59064badc3a68999fa403b22c"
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
    assert_match version.to_s, shell_output("#{bin}/cargo-readme --version")

    (testpath/"Cargo.toml").write <<~TOML
      [package]
      name = "test"
      version = "0.1.0"
      edition = "2018"
    TOML

    (testpath/"src/lib.rs").write <<~RUST
      //! # Example
      //!
      //! ```
      //! assert_eq!(2 + 2, 4);
      //! ```
    RUST

    system bin/"cargo-readme", "readme", "--output", testpath/"README.md"
    assert_match "# test", (testpath/"README.md").read
  end
end
