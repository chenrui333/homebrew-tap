class LynWeather < Formula
  desc "Weather forecasts and alerts from MET Norway"
  homepage "https://src.timharek.no/tim/lyn"
  url "https://src.timharek.no/tim/lyn/archive/v1.5.1.tar.gz"
  sha256 "cde8d1676b30f5b7e26267b3b8ce3be78aee2cfd7d9866e0905ebafa55397a50"
  license "GPL-3.0-only"
  head "https://src.timharek.no/tim/lyn.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6cd8f484cee4a90e781cde8efcf6f54b0cd709843a6fd043a8822dcb82881da6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f661024681ce36357ddd487d072ebdc5a47c1f5409d17f2dd02b0654fe6beb18"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f661024681ce36357ddd487d072ebdc5a47c1f5409d17f2dd02b0654fe6beb18"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "34ab1c5a9831f354c0945bebdcbd670280dfdf2f078a78feeae4fab76c24b315"
    sha256 cellar: :any,                 x86_64_linux:  "69cd0ba31d40e43cf61a21a3171598bad663ff62ddcbac830fc3ff5d8bb16da9"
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
