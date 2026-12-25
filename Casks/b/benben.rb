cask "benben" do
  version "0.7.1"
  sha256 "37f6545c35f35d952c313e9f9398b01c7bc67957457b1f35a29056291ead8165"

  url "https://chiselapp.com/user/MistressRemilia/repository/benben/uv/benben-#{version}-x86_64.AppImage"
  name "Benben"
  desc "Command-line audio player and converter"
  homepage "https://chiselapp.com/user/MistressRemilia/repository/benben/"

  livecheck do
    url "https://chiselapp.com/user/MistressRemilia/repository/benben/wiki?name=Releases"
    regex(/>\s*Benben\s+v?(\d+(?:\.\d+)+)\s*</i)
  end

  depends_on arch: :x86_64
  depends_on :linux

  binary "benben-#{version}-x86_64.AppImage", target: "benben"

  zap trash: [
    "~/.config/benben",
    "~/.local/share/benben",
  ]
end
