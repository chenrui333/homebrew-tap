class Cnspec < Formula
  desc "Open source, cloud-native security and policy project"
  homepage "https://github.com/mondoohq/cnspec"
  url "https://github.com/mondoohq/cnspec/archive/refs/tags/v14.25.0.tar.gz"
  sha256 "f8ee76122db8b612d5aa7aa646a14de1998b304a16775b0e902d9b8ca302604d"
  license "BUSL-1.1"
  head "https://github.com/mondoohq/cnspec.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "64389f741f67cd9432e4f486f2cfd3513ebdff934ec594913e01f25a367b031e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7fbdaf900f7d70c355ec72bfa13e5491c33eb2b61c7463885bb72b31811312b5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3842458c12fd76b08f510de040a49760919597b4aabde4d0409d05599a51ca98"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "f3341cc80aad90aca5766e79966633cea05005630c6338a54a704a835863742a"
    sha256 cellar: :any,                 x86_64_linux:  "e875013216be36350548ff31a5a8569b80567ec1aed15eead8756330698b65bf"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # Otherwise every command may download a prebuilt release and run it in place of this build.
    # `cnspec update` still works on request.
    inreplace "apps/cnspec/cnspec.go", /^(\s+Enabled:\s+)true,$/, "\\1false,"

    ldflags = "-X go.mondoo.com/cnspec.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./apps/cnspec"

    generate_completions_from_executable(bin/"cnspec", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cnspec --auto-update=false version")

    output = shell_output("#{bin}/cnspec --auto-update=false policy list 2>&1", 1)
    assert_match "Error: cnspec has no credentials. Log in with `cnspec login`", output
  end
end
