class Podliner < Formula
  desc "Podcast player for the terminal with offline queue and gPodder sync"
  homepage "https://github.com/timkicker/podliner"
  url "https://github.com/timkicker/podliner/archive/refs/tags/v2.5.2.tar.gz"
  sha256 "4686a161cf98b7f957574848ee0a04254c21fec0ae11ad5c119cdf600620186e"
  license all_of: [
    "GPL-3.0-only",
    "LGPL-2.1-or-later", # LibVLCSharp
  ]
  head "https://github.com/timkicker/podliner.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "9e01b67bbde72c84a4e960c246cde7493e901c7f3effe8fe3fefa85aadabe3f6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "18e12bdca571be2338fb90d417fe16b074876826939df84850cb91a70a51026f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "36c4b3a16f22e90e8d970ab00487146fb5dd091da82a8d40d6a9c1a53d7fb365"
    sha256 cellar: :any,                 arm64_linux:   "404dc9c7ce387b642dfdb60f2fc709ac9abf719eea5df6c170abd5b2282179a9"
    sha256 cellar: :any,                 x86_64_linux:  "a7d55c94c68ffb8aad3011dfe0d68e39fc028bda5fbd2fc02fb875c5ed303cb5"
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
      -p:Version=#{version}
    ]
    system "dotnet", "publish", "Podliner.App/Podliner.App.csproj", *args
    (bin/"podliner").write_env_script libexec/"podliner", DOTNET_ROOT: formula_dotnet.opt_libexec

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
    refute_match(/miniaudio|skeychain/, (libexec/"podliner.deps.json").read)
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
