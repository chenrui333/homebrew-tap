class Stax < Formula
  desc "Manage stacked Git branches and pull requests"
  homepage "https://github.com/cesarferreira/stax"
  url "https://github.com/cesarferreira/stax/archive/refs/tags/v0.126.0.tar.gz"
  sha256 "2b240fd42f89cadf0702389e55118b3d1465f3d33194e170990b6ed697a9c938"
  license "MIT"
  head "https://github.com/cesarferreira/stax.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "5863de07f0e35589ecb710f8447a09ff9572e418ad37cc4f6f929efd5aaef140"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "cdf1060bd95b3b88d567c82102158d32507c5ac05924cd3c559fd1ef661ccbcf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "778034a24d13a525da9b10915d1c174b7a1a300f50ad139b5d587adac2d7c953"
    sha256 cellar: :any,                 arm64_linux:   "b59364dbd06a2aeff74c2a221c7fd1037983509da8e3c32fbbeb0027fe58360e"
    sha256 cellar: :any,                 x86_64_linux:  "3c10ce4ad9c209d75b5e3a8f17c6a598f244c7b5c34656c3206270bce1a75437"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  # libgit2 is bundled because upstream requires its experimental SHA-256 ABI.
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  conflicts_with "schemathesis", "st", because: "all install `st` binaries"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    # Upstream generates completions for the short `st` command.
    ENV["STAX_DISABLE_UPDATE_CHECK"] = "1"
    generate_completions_from_executable(bin/"st", "completions")
  end

  test do
    ENV["STAX_DISABLE_UPDATE_CHECK"] = "1"
    assert_match version.to_s, shell_output("#{bin}/stax --version")
    assert_match version.to_s, shell_output("#{bin}/st --version")

    system "git", "init", "--initial-branch=main"
    system "git", "config", "user.name", "BrewTestBot"
    system "git", "config", "user.email", "BrewTestBot@example.com"
    system "git", "commit", "--allow-empty", "--message", "Initial commit"
    system bin/"stax", "init", "--trunk", "main"
    system bin/"stax", "create", "feature-login", "--yes"

    status = JSON.parse(shell_output("#{bin}/stax status --json"))
    assert_equal "main", status.fetch("trunk")
    assert_equal "feature-login", status.fetch("current")
    branch = status.fetch("branches").find { |item| item.fetch("name") == "feature-login" }
    assert_equal "main", branch.fetch("parent")
  end
end
