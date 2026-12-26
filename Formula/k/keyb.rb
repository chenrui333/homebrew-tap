class Keyb < Formula
  desc "Create and view custom hotkey cheatsheets in the terminal"
  homepage "https://github.com/kencx/keyb"
  url "https://github.com/kencx/keyb/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "f3725e545556f34ddb24aa4a079b7ee650a4558bb8c22f84792c59ea53becec4"
  license "MIT"
  head "https://github.com/kencx/keyb.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e9d7c6cce1c48e599fad349e69a315c73544654f2b700493b71bb841a54b8a51"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "dd8dc92e6147a47ffcb4b2284c00ffbca8b502ac9def154e46f242d75d3cb51e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "dd8dc92e6147a47ffcb4b2284c00ffbca8b502ac9def154e46f242d75d3cb51e"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "e1f747e9acfa7ec0dbbdeaa64df4bd65b55b242da5ee222d1ee83129adfd9ccc"
    sha256 cellar: :any,                 x86_64_linux:  "28179b80dfd5e28c040f0869fecbf2ed13eb7f60535d77060671966539c39140"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/keyb --version")

    (testpath/"keyb.yml").write <<~YAML
      - name: vim
        keybinds:
          - name: quit
            key: ":q"
    YAML
    system bin/"keyb", "-k", "keyb.yml", "add", "-b", "vim; save; :w"
    system bin/"keyb", "-k", "keyb.yml", "-e", "keyb.json"
    expected = [{ "name" => "vim", "keybinds" => [{ "name" => "quit", "key" => ":q" },
                                                  { "name" => "save", "key" => ":w" }] }]
    assert_equal expected, JSON.parse((testpath/"keyb.json").read)
  end
end
