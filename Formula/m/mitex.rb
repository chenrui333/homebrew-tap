class Mitex < Formula
  desc "Minimal TeX Equations Support"
  homepage "https://github.com/mitex-rs/mitex"
  url "https://github.com/mitex-rs/mitex/archive/refs/tags/0.2.8.tar.gz"
  sha256 "bb3cf2c2c7a3f692f4c6bda8b8e37f3591cbb69adabf627067db02aa6ef42794"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d62794190238c88f59f64f8e44500efc40111e249fc9ba2490fb80b086cda54d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "74adc3eda1e8a183c42c7cf1b4b40d5624869212c3137a0e9b8c6ad2eb0f65ad"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d2675c9c69c0750baefb740477ba90db11cdfe862504d40fa3067c405fc53c26"
    sha256 cellar: :any,                 arm64_linux:   "eea478e08999e8e846483271267455a30112c7f9d7510b27b430e3c28f0c3544"
    sha256 cellar: :any,                 x86_64_linux:  "ed2a4f00c96397b32efe48e70f6f50eb248739e8bb0c2a52411dae374007633a"
  end

  depends_on "rust" => :build

  # Supplies the default specification embedded by mitex-spec-gen at compile time.
  resource "artifacts" do
    url "https://static.crates.io/crates/mitex-spec-gen/mitex-spec-gen-0.2.4.crate"
    sha256 "a1e9ef918ec9c2a14e60ebb20275684b483d23afb5c3314127c9eb46ce74ae68"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    spec_dir = buildpath/"crates/mitex-spec-gen/assets/artifacts/spec"
    resource("artifacts").stage do
      spec_dir.install "assets/artifacts/spec/default.rkyv"
    end

    system "cargo", "install", *std_cargo_args(path: "crates/mitex-cli")

    [bash_completion/"mitex", fish_completion/"mitex.fish", zsh_completion/"_mitex"].each do |completion_file|
      rm completion_file if completion_file.exist?
    end
    generate_completions_from_executable(bin/"mitex", "completion")
    system bin/"mitex", "manual", man1
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mitex --version")

    (testpath/"main.tex").write <<~TEX
      \\newcommand{\\f}[2]{#1f(#2)}
        \\f\\relax{x} = \\int_{-\\infty}^\\infty
          \\f\\hat\\xi\\,e^{2 \\pi i \\xi x}
          \\,d\\xi
    TEX

    system bin/"mitex", "compile", "main.tex", "main.typ"
    assert_path_exists testpath/"main.typ", "main.typ was not generated"
  end
end
