class Podliner < Formula
  desc "Podcast player for the terminal with offline queue and gPodder sync"
  homepage "https://github.com/timkicker/podliner"
  url "https://github.com/timkicker/podliner/archive/refs/tags/v2.5.1.tar.gz"
  sha256 "cab818d440ffc9a58a76ca596d8d5034b3d71bbdffcd768cd757baad7747a779"
  license all_of: [
    "GPL-3.0-only",
    "LGPL-2.1-or-later", # LibVLCSharp
  ]
  revision 1
  head "https://github.com/timkicker/podliner.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c6cdff356f823827bd05cb059ac4863664a7639e568e366a6da9ef260452dc4a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "bbf9e7e1917982631c6f641ce8f9fff510afc2f70e62ddb3da75dafe1f2d8d76"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "bbf9e7e1917982631c6f641ce8f9fff510afc2f70e62ddb3da75dafe1f2d8d76"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "8ffd3bf31393e0621331d4606925baf5464dc3d2d947de15525cbea4f558dd1e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "0217d42c3a361b5bd3d2a0320daf7cdc2a9c4ee9b72b209b023f5631dc30bf82"
  end

  depends_on "dotnet@10"
  depends_on "mpv"

  # The LibVLCSharp package has no license file.
  resource "libvlcsharp-license" do
    url "https://raw.githubusercontent.com/videolan/libvlcsharp/89417b0484fdc20c7efd8134ea7c910c405adc5f/LICENSE"
    sha256 "20c17d8b8c48a600800dfd14f95d5cb9ff47066a9641ddeab48dc54aec96e331"
  end

  deny_network_access!

  def fetch
    ENV["XDG_RUNTIME_DIR"] = buildpath
    inreplace "Podliner.Infra/Podliner.Infra.csproj" do |s|
      # Drop the bundled VLC libraries, which only work on Windows.
      s.gsub! '<PackageReference Include="VideoLAN.LibVLC.Windows" Version="3.0.20" />', ""
      # Leave out the prebuilt native libraries. Podliner then plays through mpv and skips the system keyring.
      s.gsub! 'Include="KeySharp"', 'Include="KeySharp" ExcludeAssets="native"'
      s.gsub! 'Include="SoundFlow"', 'Include="SoundFlow" ExcludeAssets="native"'
    end

    # Set the framework in the projects, because `dotnet publish` ignores `-p:TargetFramework` when it restores.
    inreplace %w[App Core Infra].map { |name| "Podliner.#{name}/Podliner.#{name}.csproj" },
              "<TargetFramework>net9.0<", "<TargetFramework>net#{formula_dotnet.version.major_minor}<"

    system "dotnet", "restore", "Podliner.App/Podliner.App.csproj", "--use-current-runtime"
  end

  def install
    ENV["DOTNET_CLI_TELEMETRY_OPTOUT"] = "true"
    ENV["XDG_RUNTIME_DIR"] = buildpath

    args = %W[
      --configuration Release
      --no-restore
      --no-self-contained
      --output #{libexec}
      --use-current-runtime
      -p:DebugType=None
      -p:UseAppHost=false
      -p:Version=#{version}
    ]
    system "dotnet", "publish", "Podliner.App/Podliner.App.csproj", *args
    # macOS kills executables whose name ends in `.app`: https://github.com/dotnet/sdk/issues/45541
    (bin/"podliner").write_env_script formula_dotnet.opt_bin/"dotnet", libexec/"Podliner.App.dll",
                                      DOTNET_ROOT: formula_dotnet.opt_libexec

    doc.install "THIRD_PARTY_NOTICES.md"
    resource("libvlcsharp-license").stage { (doc/"licenses/LibVLCSharp").install "LICENSE" }
  end

  def formula_dotnet = Formula["dotnet@10"]

  def caveats
    <<~EOS
      This build leaves out prebuilt native libraries, so:
        - Audio plays through mpv, or VLC if you have it. The `builtin` engine is not available.
        - The system keyring is not used. `:sync login` saves your gPodder
          password as plain text in `gpodder.json`.
    EOS
  end

  test do
    ENV["DOTNET_SYSTEM_GLOBALIZATION_INVARIANT"] = "1"
    assert_match version.to_s, shell_output("#{bin}/podliner --version")
    refute_path_exists libexec/"Podliner.App"
    refute_match(/miniaudio|skeychain/, (libexec/"Podliner.App.deps.json").read)
    assert_empty libexec.glob("**/*.{dylib,so}")

    # Without a terminal, the OPML options run on their own and exit.
    ENV["XDG_CONFIG_HOME"] = testpath/"config"
    (testpath/"in.opml").write <<~XML
      <?xml version="1.0"?>
      <opml version="2.0"><head><title>Feeds</title></head><body>
      <outline text="Brew Talk" type="rss" xmlUrl="http://127.0.0.1:9/brew.xml"/>
      </body></opml>
    XML
    shell_output("#{bin}/podliner --no-file-logs --offline --opml-import in.opml 2>&1")
    shell_output("#{bin}/podliner --no-file-logs --offline --opml-export out.opml 2>&1")
    assert_match "http://127.0.0.1:9/brew.xml", (testpath/"out.opml").read
  end
end
