class Voxtype < Formula
  desc "Push-to-talk local voice transcription for Linux and macOS"
  homepage "https://voxtype.io/"
  url "https://github.com/peteonrails/voxtype/archive/refs/tags/v2.0.0.tar.gz"
  sha256 "9362ca5f6870f6ce2dc68041c471ebce458007f065f69a03e0f3d331e9c5c677"
  # Voxtype is MIT; its speech engine voxasr, which is linked in, is AGPL.
  license all_of: ["MIT", "AGPL-3.0-or-later"]
  head "https://github.com/peteonrails/voxtype.git", branch: "dev"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "64d84ee0f091ba635d6068cc0d031f0f3163520e7eca6aa91c24362611d063ee"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "34c8258657bdb8ab0e074febecfeb45262d819a24395da1ed5a69015ce7e2e45"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9138ccbe22c9d2a465cbfc1b24ddf270db5919abc06126349b8f8a025e60e6dc"
    sha256 cellar: :any,                 arm64_linux:   "d7784d0b2d7efc9c731a661f57e1b46224d80fd2cecbe9a58528ca8e1ec71b08"
    sha256 cellar: :any,                 x86_64_linux:  "dceeacd53a1932718aa598a302b94bd946b7c9afba1a885438d89cf20d5c20ca"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_macos do
    depends_on macos: :ventura
  end

  on_linux do
    depends_on "alsa-lib"
    depends_on "libnotify"
    depends_on "wl-clipboard"
    depends_on "wtype"
    depends_on "xclip"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args, "--bin", "voxtype"

    # Cargo keeps build script output in `voxtype-<hash>` or, with newer versions, in `voxtype/<hash>`.
    generated = buildpath.glob("target/release/build/voxtype{-,/}*/out/man").first.dirname
    bash_completion.install generated/"completions/voxtype.bash" => "voxtype"
    zsh_completion.install generated/"completions/voxtype.zsh" => "_voxtype"
    fish_completion.install generated/"completions/voxtype.fish"
    man1.install generated.glob("man/*.1")

    # The licence texts of voxasr are only in its Git checkout, which stays in Cargo's cache.
    metadata = Utils.safe_popen_read("cargo", "metadata", "--offline", "--locked", "--format-version=1",
                                     "--filter-platform=host-tuple").dup.force_encoding(Encoding::UTF_8)
    engine = JSON.parse(metadata)["packages"].find { |package| package["name"] == "voxasr" }
    voxasr = Pathname(engine["manifest_path"]).dirname.parent.parent
    (doc/"voxasr/third_party").mkpath
    cp [voxasr/"LICENSE", voxasr/"NOTICE", voxasr/"PROVENANCE.md"], doc/"voxasr"
    cp voxasr/"third_party/LICENSE-APACHE", doc/"voxasr/third_party"
  end

  def caveats
    <<~EOS
      No speech model is installed. Run `voxtype configure` to choose one, or
      start the daemon, which asks before it downloads one or uses the cloud.
      ONNX models of Voxtype 1.x no longer run. `voxtype setup migrate` lists
      their replacements.
      Speech recognition uses the CPU, or on Linux a Vulkan GPU if the system
      has libvulkan and a driver. The on-screen display is not built.
      macOS support is upstream beta. Grant microphone and Input Monitoring
      permissions yourself when using dictation; installation does not alter
      permissions, signatures, or quarantine settings.
      Linux alternative eitype/dotool/ydotool drivers require separate setup;
      uinput device access and helper daemons remain operator-managed.
    EOS
  end

  service do
    run [opt_bin/"voxtype", "daemon"]
    keep_alive true
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/voxtype --version")
    # Persisted recording state must not masquerade as a live dictation daemon.
    (testpath/"state").write "recording\n"
    (testpath/"config.toml").write "state_file = \"#{testpath}/state\"\n"
    ENV["XDG_RUNTIME_DIR"] = testpath.to_s
    assert_equal "stopped", shell_output("#{bin}/voxtype --config #{testpath}/config.toml status").strip

    # A model of 1.x must lead to the offer to replace it.
    (testpath/"old.toml").write <<~TOML
      engine = "parakeet"

      [parakeet]
      model = "parakeet-tdt-0.6b-v3"
    TOML
    assert_match "parakeet-tdt-0.6b-v3-Q8_0.gguf",
                 shell_output("#{bin}/voxtype --config #{testpath}/old.toml setup migrate")
  end
end
