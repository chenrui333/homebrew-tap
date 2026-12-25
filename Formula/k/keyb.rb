class Keyb < Formula
  desc "Create and view custom hotkey cheatsheets in the terminal"
  homepage "https://github.com/kencx/keyb"
  url "https://github.com/kencx/keyb/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "f3725e545556f34ddb24aa4a079b7ee650a4558bb8c22f84792c59ea53becec4"
  license "MIT"
  head "https://github.com/kencx/keyb.git", branch: "master"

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
