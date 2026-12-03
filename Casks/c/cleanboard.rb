cask "cleanboard" do
  version "2.5.7"
  sha256 "8078b4412548e18f4fe4fe3a7429d02e533caaaa49972667299a47c6827fb8af"

  url "https://github.com/tompodab/cleanboard/releases/download/#{version}/CleanBoard-#{version}.dmg"
  name "CleanBoard"
  desc "Lightweight app that removes formatting from copied text by hitting copy twice"
  homepage "https://cleanboard.app/"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :monterey

  app "CleanBoard.app"

  zap trash: [
    "~/Library/Application Support/com.tompod.cleanboard",
    "~/Library/HTTPStorages/com.tompod.cleanboard",
    "~/Library/Preferences/com.tompod.cleanboard.plist",
    "~/Library/Preferences/com.tompod.cleanboard.revenuecat.etags.plist",
  ]
end
