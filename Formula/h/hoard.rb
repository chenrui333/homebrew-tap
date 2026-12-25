class Hoard < Formula
  desc "Command organizer for saving and reusing shell commands"
  homepage "https://github.com/Hyde46/hoard"
  url "https://github.com/Hyde46/hoard/archive/refs/tags/v1.4.2.tar.gz"
  sha256 "5d9cdd2ac78f916524404d8ca5fea26fb06a101fae8f1ac0194d772a6da73929"
  license "MIT"
  head "https://github.com/Hyde46/hoard.git", branch: "main"

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@3"
  end

  deny_network_access!

  def fetch
    # The lockfile has time 0.3.16, but this formula has only been built and tested with 0.3.36.
    # TODO: Remove once a build without this update passes on a runner.
    system "cargo", "update", "--package", "time@0.3.16", "--precise", "0.3.36"

    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # Every command, including `--version`, prompts until a configuration exists.
    (testpath/".config/hoard/config.yml").write <<~YAML
      version: #{version}
      default_namespace: default
      config_home_path: #{testpath}/.config/hoard
      trove_path: #{testpath}/.config/hoard/trove.yml
      query_prefix: "  >"
      primary_color: [242, 229, 188]
      secondary_color: [181, 118, 20]
      tertiary_color: [50, 48, 47]
      command_color: [180, 118, 20]
      parameter_token: "#"
      parameter_ending_token: "!"
      read_from_current_directory: false
      sync_server_url: http://127.0.0.1/
      api_token: ~
      gpt_api_key: ~
    YAML
    assert_match version.to_s, shell_output("#{bin}/hoard --version")

    (testpath/"import.yml").write <<~YAML
      version: #{version}
      commands:
        - name: list_kegs
          namespace: brew
          tags: [brew]
          command: brew list --versions
          description: List installed kegs
    YAML
    system bin/"hoard", "import", "--uri", "import.yml"
    assert_match "brew list --versions", shell_output("#{bin}/hoard pick --name list_kegs")
    assert_match "Removed [list_kegs]", shell_output("#{bin}/hoard remove --name list_kegs")
    refute_match "list_kegs", (testpath/".config/hoard/trove.yml").read
  end
end
