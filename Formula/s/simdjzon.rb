class Simdjzon < Formula
  desc "Simdjson ported to zig"
  homepage "https://github.com/archaistvolts/simdjson-z"
  url "https://github.com/archaistvolts/simdjson-z.git",
      tag:      "0.16.0",
      revision: "3f62a2e9db86cf15f0f24b6e2cf19da532a8d76e"
  license "Apache-2.0"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 2
    manifest_sha256 "af5278085adcecec6888d5ee896d8460fc37297d34ba8f7aae266f3c5c2cb64b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "bb32d328dbedae6a87d5c432595ba81fa65f8c062e5da45ff659ee4a5de71e72"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d8de9c513462aa090b0d5f2b92a6761e2b4719365022523f5fd5e8bb35f94932"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "ff29c9f5814d59b1488a249f5e74dbd97486e9c1b4db1202b60b379400d0b903"
  end

  depends_on "zig@0.16" => :build
  depends_on arch: :arm64 # builds for arm64 only for now

  deny_network_access!

  def install
    system "zig", "build", *std_zig_args(release_mode: :safe)
    # The build also installs its test and benchmark programs.
    rm [bin/"test", bin/"twitterbench"]
  end

  test do
    (testpath/"test.json").write <<~JSON
      {
          "Width": 800,
          "Height": 600,
          "Title": "View from my room",
          "Url": "http://ex.com/img.png",
          "Private": false,
          "Thumbnail": {
              "Url": "http://ex.com/th.png",
              "Height": 125,
              "Width": 100
          },
          "array": [
              116,
              943,
              234
          ],
          "Owner": null
      }
    JSON

    system bin/"simdjzon", testpath/"test.json"
    refute_path_exists bin/"test"
  end
end
