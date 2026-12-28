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
    manifest_sha256 "93bf2e3c49c7493f1b7c777944f76f8a68e3d534cebd0377da9af32099792cce"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d9dbea1e396ab5cf45ca73c09e2b7172f59f14f0c92fe86106fcc5f3f742dd2f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "ca408a3b3ab6767db3542063158e6d947f5a7883473151d8ebbaef0545e979f6"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "bcb17aa99c678bf965745050ef5d083470f530ca909729b19fcfb59fe6a937c6"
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
