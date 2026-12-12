class EprofilerTui < Formula
  desc "Terminal-based flamegraph viewer for OpenTelemetry eBPF profiler data"
  homepage "https://github.com/rogercoll/eprofiler-tui"
  url "https://github.com/rogercoll/eprofiler-tui.git",
      tag:      "v0.4.0",
      revision: "6b5377ddda88c963a289baa8f12660cd64d478ce"
  license "Apache-2.0"
  head "https://github.com/rogercoll/eprofiler-tui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e60fe0ed014fbd3ab0be5b266a42936c97a8fc09188f7f2ed79592a0b0fd4895"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "68860884d150a22c66cd4455855333fe63222ef704f56703cda48d159a278332"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "926d4c0e9e04df1b9b7fa6366ac31b9b510aed00fac4d6a44996ad64207b5259"
    sha256 cellar: :any,                 arm64_linux:   "d3a3325bf2d0bebe9def9ce11798064563879e38a33b3c69d58ca2fa48a0585a"
    sha256 cellar: :any,                 x86_64_linux:  "249e0a52ab5260591d568cd8e2c6e3799a6dd83e62bd803731824a60775415fb"
  end

  depends_on "cmake" => :build
  depends_on "protobuf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    require "open3"

    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    output, status = Open3.capture2e(bin/"eprofiler-tui", "--not-a-real-option")
    refute_predicate status, :success?
    assert_match "not-a-real-option", output
  end
end
