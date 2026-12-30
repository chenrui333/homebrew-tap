cask "excalidraw" do
  url_end = on_system_conditional macos: "-arm64.dmg", linux: ".AppImage"

  version "1.1.0"
  sha256 arm:          "196cdc4c715bf301a7eea7c64d4f943a338e324440e9f371cfb47b969658a189",
         x86_64_linux: "7c88d871e877f068ae77a688016f1767e733706b12755801c013f8389d23bedd"

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :ventura

    app "Excalidraw.app"

    uninstall quit: "app.excalidraw"

    zap trash: [
      "~/Library/Application Support/com.apple.sharedfilelist/com.apple.LSSharedFileList.ApplicationRecentDocuments/app.excalidraw.sfl*",
      "~/Library/Application Support/Excalidraw",
      "~/Library/Preferences/app.excalidraw.plist",
    ]
  end
  on_linux do
    depends_on arch: :x86_64

    app_image "Excalidraw-#{version}.AppImage", target: "Excalidraw.AppImage"

    zap trash: "~/.config/Excalidraw"
  end

  url "https://github.com/pgkt04/excalidraw-desktop/releases/download/v#{version}/Excalidraw-#{version}#{url_end}"
  name "Excalidraw Desktop"
  desc "Unofficial desktop client for Excalidraw"
  homepage "https://github.com/pgkt04/excalidraw-desktop"
end
