class LynWeather < Formula
  desc "Weather forecasts and alerts from MET Norway"
  homepage "https://src.timharek.no/tim/lyn"
  url "https://src.timharek.no/tim/lyn/archive/v1.5.2.tar.gz"
  sha256 "6b06897a194f12c877e7c99d26faa25702ce285468c8a81c66e0996c65b310da"
  license "GPL-3.0-only"
  head "https://src.timharek.no/tim/lyn.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0224017f5dccd61ede5ba711b4f7f8aac10456bdda8fd44232200b0e642407e9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b49cbe7fb4af2ff1240c8ab68a4534ac25c43245b61933c75512574817c75a17"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b49cbe7fb4af2ff1240c8ab68a4534ac25c43245b61933c75512574817c75a17"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "510c783812c1350d7fd3f833e50aef3bfae6b7e1f3d02fff6896ea29ee09841e"
    sha256 cellar: :any,                 x86_64_linux:  "a36d661cc1bc4f76151515a0e09702bc1cb09dddd7e75dcb6a141d511ace35b3"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}", output: bin/"lyn"), "./cmd/lyn"

    generate_completions_from_executable(bin/"lyn", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lyn --version")

    # Configured coordinates skip geocoding, and an unexpired cache entry skips the forecast request.
    (testpath/"lyn.toml").write <<~TOML
      cache_dir = "#{testpath}/cache"

      [location]
      name = "Homebrew"
      latitude = 60.3913
      longitude = 5.3221
    TOML
    now = Time.now.utc
    hour = Time.utc(now.year, now.month, now.day, now.hour)
    entries = [hour, hour + 3600].map do |time|
      {
        time: time.iso8601, temperature: 14.6, precipitation: 0, wind: { speed: 1.9, direction: 343.5 },
        uvIndex: 0, symbolCode: "fair_night", dewpoint: 5, humidity: 50, cloudCover: 10
      }
    end
    location = { Name: "Homebrew", Latitude: 60.3913, Longitude: 5.3221 }
    (testpath/"cache/lyn-homebrew.json").write JSON.generate(
      forecast: { Location: location, expires: (now + 86_400).iso8601, lastModified: now.iso8601, entries: },
    )

    output = shell_output("#{bin}/lyn now --config #{testpath}/lyn.toml")
    assert_match "Homebrew - ", output
    assert_match(/Temperature\s+15 °C/, output)
  end
end
