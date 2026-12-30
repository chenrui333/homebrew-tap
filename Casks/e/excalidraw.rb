cask "excalidraw" do
  url_end = on_system_conditional macos: "-arm64.dmg", linux: ".AppImage"

  version "1.0.12"
  sha256 arm:          "d55631b015eb536815fde70d9f17ed1adf2fab33900d7fceede86770e8c614a1",
         x86_64_linux: "de4e7d4005d5cf2f97c84806e5dc29aa0f9151f9d8349a3e5cd744d715cdbbc0"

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
