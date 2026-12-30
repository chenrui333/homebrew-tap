cask "focus-editor" do
  version "0.3.9-sdl"
  # The macOS disk image is universal.
  sha256 arm:          "3fe9be043a0cfd9e2865af687c84aa57effa9b9921491ba8c5ba83ee61aa87b2",
         intel:        "3fe9be043a0cfd9e2865af687c84aa57effa9b9921491ba8c5ba83ee61aa87b2",
         x86_64_linux: "9ca1ba3119041307832f456e9ef9282c577b7e148a89c873e5063478c6a24d63"

  on_macos do
    url "https://github.com/focus-editor/focus/releases/download/#{version}/Focus-#{version}.dmg"

    app "Focus.app"

    zap trash: "~/Library/Application Support/dev.focus-editor"
  end
  on_linux do
    url "https://github.com/focus-editor/focus/releases/download/#{version}/focus-linux"

    depends_on arch: :x86_64

    # Focus writes a desktop entry with `Exec=focus`, the name that upstream's packages install.
    binary "focus-linux", target: "focus"

    zap trash: [
      "~/.config/focus-editor",
      "~/.local/share/applications/dev.focus-editor.focus.desktop",
      "~/.local/share/focus-editor",
    ]

    caveats "Focus needs glibc 2.38 or later and a Vulkan driver."
  end

  name "Focus"
  desc "Simple and fast text editor"
  homepage "https://focus-editor.dev/"

  # Upstream adds a suffix to some versions, for example `0.3.9-sdl`, the successor of `0.3.9`.
  livecheck do
    url :url
    regex(/^v?(\d+(?:\.\d+)+(?:-\w+)?)$/i)
    strategy :github_latest
  end
end
