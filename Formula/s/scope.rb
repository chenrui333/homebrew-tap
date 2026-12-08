class Scope < Formula
  desc "Serial monitor with scripting support"
  homepage "https://github.com/matheuswhite/scope-rs"
  url "https://github.com/matheuswhite/scope-rs/archive/refs/tags/v0.7.1.tar.gz"
  sha256 "96e67597f2fe1fd130ab03a6c04927ca01f038702d5f2a971d1c63f6b2e75029"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/matheuswhite/scope-rs.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "fbe08a0772e1973ab7eb357298a15e78689191f1ec1d959e35242c957b32f101"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1a63e91a81cabb256123f43667077c69cbdacb4ce00bd81edcd7e2b7008db6d9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3e9b9e45cba8ea22e89de6f265f413c999ad867e6ddef37eec142726673c001e"
    sha256 cellar: :any,                 arm64_linux:   "98282f40bd14394f023dfcf47537faa2b3603181dfadf9158602dfa33755b891"
    sha256 cellar: :any,                 x86_64_linux:  "0d3158b45ce5ddd4ceb0683449273a29868d59b2d78f579b407606d1713fb710"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "systemd"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"scope", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/scope --version")
    output = shell_output("#{bin}/scope --name '' list 2>&1", 1)
    assert_match "session name cannot be empty", output
  end
end
