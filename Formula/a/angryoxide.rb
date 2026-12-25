class Angryoxide < Formula
  desc "802.11 attack tool for authorized Wi-Fi security testing"
  homepage "https://github.com/Ragnt/AngryOxide"
  url "https://github.com/Ragnt/AngryOxide.git",
      tag:      "v0.9.2",
      revision: "de567b99f756d9306407bf8ce88c65daf9463d71"
  license "GPL-3.0-only"
  head "https://github.com/Ragnt/AngryOxide.git", branch: "master"

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on :linux
  depends_on "sqlite"
  depends_on "zlib-ng-compat"

  deny_network_access!

  def fetch
    # TODO: Remove once a release reports its own version.
    # https://github.com/Ragnt/AngryOxide/issues/68
    inreplace "Cargo.toml", 'version = "0.9.1"', "version = \"#{version}\"" if build.stable?

    # TODO: Remove once the lockfile includes the `time` type inference fix.
    # https://github.com/time-rs/time/issues/681
    system "cargo", "update", "--package", "time", "--precise", "0.3.36"

    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Link to Homebrew SQLite instead of the bundled copy.
    system "cargo", "install", "--no-default-features", *std_cargo_args

    bash_completion.install "completions/bash_angryoxide_completions" => "angryoxide"
    zsh_completion.install "completions/zsh_angryoxide_completions" => "_angryoxide"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/angryoxide --version")

    output = shell_output("#{bin}/angryoxide --interface brewtest0 --headless --notransmit 2>&1", 1)
    assert_match "You need to run as root!", output

    output = shell_output("#{bin}/angryoxide --interface brewtest0 --rate 9 2>&1", 2)
    assert_match "9 is not in 1..=3", output
  end
end
