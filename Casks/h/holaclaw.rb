cask "holaclaw" do
  version "1.7.1"
  sha256 "25f075c889d3427f88c85c59a76da8677c82b806762711d0b2baa5784fcaed1b"

  url "https://downloads.holaclaw.ai/releases/#{version}/holaclaw_#{version}_universal.dmg"
  name "HolaClaw"
  desc "Personal local-first AI assistants"
  homepage "https://holaclaw.ai/"

  livecheck do
    url "https://downloads.holaclaw.ai/releases/latest/latest.json"
    strategy :json do |json|
      json["version"]
    end
  end

  depends_on arch: :arm64
  depends_on macos: :ventura

  app "holaclaw.app"

  uninstall launchctl: "dev.endor.holaclaw.vf-daemon",
            quit:      "dev.endor.holaclaw"

  zap trash: [
    "~/Library/Application Support/dev.endor.holaclaw",
    "~/Library/Application Support/HolaClaw",
    "~/Library/Caches/dev.endor.holaclaw",
    "~/Library/Caches/HolaClaw",
    "~/Library/LaunchAgents/dev.endor.holaclaw.vf-daemon.plist",
    "~/Library/Preferences/ai.holaclaw.app.plist",
    "~/Library/WebKit/dev.endor.holaclaw",
  ]
end
