cask "focus-editor" do
  arch arm: "Apple", intel: "Intel"

  version "0.3.9"
  sha256 arm:          "6ea6c86bd81b27d3e85dd1de96b63086d8b4365d16ddfbf350c7869d86869f16",
         intel:        "1c902ffeecbd45bd5324f764a783715e77537aa302c9af00c8af4baee305e51f",
         x86_64_linux: "138d8ef460f56842b9f3dddf3d16d481295c8db8b598409a096d82d45569a5ba"

  on_macos do
    url "https://github.com/focus-editor/focus/releases/download/#{version}/Focus-#{version}-#{arch}.dmg"

    app "Focus.app"

    zap trash: "~/Library/Application Support/dev.focus-editor"
  end
  on_linux do
    url "https://github.com/focus-editor/focus/releases/download/#{version}/focus-linux"

    depends_on arch: :x86_64

    # Upstream's generated desktop entry hardcodes `Exec=focus-linux`, so keep that name on the PATH.
    binary "focus-linux"

    zap trash: [
      "~/.config/focus-editor",
      "~/.local/share/applications/dev.focus-editor.focus.desktop",
      "~/.local/share/focus-editor",
    ]
  end

  name "Focus"
  desc "Simple and fast text editor"
  homepage "https://focus-editor.dev/"
end
