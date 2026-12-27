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
    manifest_sha256 "a79dfb9ac408c887e5e6c2860e72d62fddaf0f92c634354dc7e22f3a2bd4a43e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "5b22bc30da93a26e53273181f8c0515fbffb8e7b35fd3baa00f665cf9dbde0ae"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "21702bf84736b7a5db8cea14e4b965202ab980f5a4fb7c0ae38fc064b8936bed"
    sha256 cellar: :any,                 arm64_linux:   "0152ec9713b542df0d9d21b9ed877f5fdeb2065d14cf89386346e11994cc4aaa"
    sha256 cellar: :any,                 x86_64_linux:  "17e558a44d04a703c3fd8c4cfa5abfbab799b1dbed3ca91c0412ce1c1a515e2e"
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
