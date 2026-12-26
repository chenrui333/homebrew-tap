class PatchHub < Formula
  desc "TUI for Linux kernel patches on lore.kernel.org"
  homepage "https://github.com/kworkflow/patch-hub"
  url "https://github.com/kworkflow/patch-hub/archive/refs/tags/v0.1.7.tar.gz"
  sha256 "49eb03aedfa480884301a2f561160d9a15eef9c37d2f8bf8646a8c83f3bba307"
  license "GPL-2.0-only"
  head "https://github.com/kworkflow/patch-hub.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6c56b0bb007b488cbf3a4341fef5e117aaefadfa12c67dd90b3013c2a0f66aaa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1b00d20e0629ba14038bb8ba26dc6d0da37d340e2d9d3b65b9928fd004d25c64"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "41e50bdb5014041872c3fd1b4cf4bed81586e5bdd49f9487cafd57cb16da7a14"
    sha256 cellar: :any,                 arm64_linux:   "7ef0cd00a5b72f4b16c533a89c6151d1d8e281807f36aad08fe12d436a3f4b72"
    sha256 cellar: :any,                 x86_64_linux:  "d1c02cf8b8eb17eeafb1a6161aec603de12f12639d6f1d74aa7294166c0a2290"
  end

  depends_on "rust" => :build
  depends_on "b4"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Upstream denies all compiler warnings, which breaks the build with newer Rust releases.
    inreplace "Cargo.toml", 'warnings = "deny"', 'warnings = "warn"'
    system "cargo", "install", *std_cargo_args
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/patch-hub --version")

    env = { "PATCH_HUB_PAGE_SIZE" => "42" }
    command = "#{bin}/patch-hub --show-configs"
    output = +""
    PTY.spawn(env, "/bin/sh", "-c", "stty cols 120 rows 40; exec #{command}") do |r, _w, pid|
      Timeout.timeout(30) do
        loop { output << r.readpartial(4096) }
      rescue EOFError, Errno::EIO
        nil
      ensure
        begin
          Process.kill("TERM", pid)
        rescue Errno::ESRCH
          nil
        end
      end
    end
    assert_match "patch-hub configurations:", output
    assert_match '"page_size": 42', output
    assert_path_exists testpath/".config/patch-hub/config.json"
  end
end
