class Simutil < Formula
  desc "Manage mobile simulators and devices"
  homepage "https://github.com/dungngminh/simutil"
  url "https://github.com/dungngminh/simutil/archive/refs/tags/cli-v1.3.1.tar.gz"
  sha256 "e8e9c0ea0a1e7c5ce18d157616d2162d7fc02bae2ff0c216b971b3bd7472d28e"
  license "MIT"
  head "https://github.com/dungngminh/simutil.git", branch: "main"

  # Upstream tags each component; the CLI uses `cli-v*` since 1.2.0.
  livecheck do
    url :stable
    regex(/^cli[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    sha256                               arm64_tahoe:   "fe6991db8040f6088265fc169bb156814e5f9ac5c2c5afdb6dd61d31731381d7"
    sha256                               arm64_sequoia: "c4a3d1b0d2b2dcd27160b59baf92f42ed0afca05acad5a7d7f7efecd2cdf85a2"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "1134c644ce8bfe823788c4367ffb2411b3bf4b1a43d9b4099853d796894aaf85"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "bface47e63b3b128d298053057477b5e4a9b20ab623f43a2190c72099882c480"
  end

  depends_on "dart-sdk"

  deny_network_access!

  def fetch
    # These workspace members need the Flutter SDK and are not part of the CLI. Without them pub has to
    # prune the lockfile, so `--enforce-lockfile` cannot be used; the remaining versions stay locked.
    inreplace "pubspec.yaml", "  - packages/simutil_h264\n  - app\n", ""
    with_env(PUB_CACHE: HOMEBREW_CACHE/"simutil--pub") do
      system "dart", "pub", "get"
    end
  end

  def install
    libexec.mkpath
    with_env(PUB_CACHE: HOMEBREW_CACHE/"simutil--pub") do
      system "dart", "compile", "aot-snapshot", "packages/simutil/bin/simutil.dart", "-o", libexec/"simutil.aot"
    end
    (bin/"simutil").write <<~SH
      #!/bin/bash
      exec "#{formula_opt_libexec("dart-sdk")}/bin/dartaotruntime" "#{libexec}/simutil.aot" "$@"
    SH
    chmod 0755, bin/"simutil"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/simutil version")
    output = shell_output("#{bin}/simutil invalid-command 2>&1", 64)
    assert_match 'Could not find a command named "invalid-command"', output
  end
end
