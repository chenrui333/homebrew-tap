class Clawpatrol < Formula
  desc "Security firewall for agents"
  homepage "https://clawpatrol.dev"
  url "https://github.com/denoland/clawpatrol/archive/refs/tags/v0.5.16.tar.gz"
  sha256 "30528f56a42df374f920289613712980a76b234c43ff646070196240ae8b1ecb"
  license "MIT"
  head "https://github.com/denoland/clawpatrol.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b6d3b812d81bf818bba94f8dbd583e3ccae4247f2a779daeba2f57badcfa3979"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d983008127dac114b5433cdc56aaa8fa7caa9fb122035204531b52fbb647a706"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d983008127dac114b5433cdc56aaa8fa7caa9fb122035204531b52fbb647a706"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "0574725a67b673257a58ffbf8a7350ee0ed37c06dcec61aabb0d24707e6386c4"
    sha256 cellar: :any,                 x86_64_linux:  "8af12408f431e3ab693f7d65a55c56f1cfb4e29a1c5c0334cbbf8b0da3794d79"
  end

  depends_on "deno" => :build
  depends_on "go@1.26" => :build

  deny_network_access!

  def fetch
    ENV["DENO_DIR"] = buildpath/".deno"

    cd "dashboard" do
      system "deno", "install"
    end
    system "go", "mod", "download"
  end

  def install
    ENV["DENO_DIR"] = buildpath/".deno"

    cd "dashboard" do
      system "deno", "install", "--cached-only"
      system "deno", "task", "build"
    end

    ldflags = "-X main.buildVersion=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/clawpatrol"

    pkgshare.install "examples"
  end

  service do
    run [opt_bin/"clawpatrol", "gateway", etc/"clawpatrol/gateway.hcl"]
    keep_alive true
    working_dir var/"clawpatrol"
    log_path var/"log/clawpatrol.log"
    error_log_path var/"log/clawpatrol.log"
  end

  def caveats
    <<~EOS
      Example gateway configs are installed under:
        #{opt_pkgshare}/examples

      To run the gateway service, create:
        #{etc}/clawpatrol/gateway.hcl
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/clawpatrol version")

    cp_r pkgshare/"examples", testpath
    output = shell_output("#{bin}/clawpatrol validate #{testpath}/examples/protocol-https.hcl")
    assert_match "ok:", output
    assert_match "1 endpoints across 1 profile(s)", output
  end
end
