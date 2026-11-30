class Lazykiq < Formula
  desc "Rich terminal UI for Sidekiq"
  homepage "https://kpumuk.github.io/lazykiq/"
  url "https://github.com/kpumuk/lazykiq/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "f6a8fe1fb0aa99b8797562a7f868d2b0d9128e3be56fa65d9683f322637868e1"
  license "MIT"
  head "https://github.com/kpumuk/lazykiq.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "1909a2a99ae0d8ee8f1085aad769c0b3da4a70bf4c6707a05fd0afd0f649a50e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "330fc0381d0e9fa081a7037a9e24eba21d16abc963c9978f61a9dfac0b002eaf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "330fc0381d0e9fa081a7037a9e24eba21d16abc963c9978f61a9dfac0b002eaf"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "6a93b3d333545d9bbd55dbab9f6f81dcb9dd5faad1c0ff1055d5cb163fbadb21"
    sha256 cellar: :any,                 x86_64_linux:  "2dc41d3458a950c56982e606fcdc81844b851ebdbef5920f0d73b010f6075436"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -s -w
      -X main.Version=#{version}
      -X main.BuiltBy=Homebrew
    ]

    system "go", "build", *std_go_args(ldflags:), "./cmd/lazykiq"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lazykiq --version")
    output = shell_output("#{bin}/lazykiq --redis not-a-url 2>&1", 1)
    assert_match "parse redis url", output
  end
end
