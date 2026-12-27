class Cnspec < Formula
  desc "Open source, cloud-native security and policy project"
  homepage "https://github.com/mondoohq/cnspec"
  url "https://github.com/mondoohq/cnspec/archive/refs/tags/v14.24.0.tar.gz"
  sha256 "24bdcead980a33260e987b7be1221a8c0acd972b75769dbffe84b154db22d595"
  license "BUSL-1.1"
  revision 1
  head "https://github.com/mondoohq/cnspec.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "59bd6a16e0d78c2b88a9a68190ebf58cf4afafe863fb72b07abe37d100bbce9d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "0bbeebbeafdc6f5ead2f3341cd942a863901d2cf8632dce228c41dae4d7149bf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "7989b2cb090b6fa7fc1015b44dfe869e87a6fced003c7a8150b5c2ce51965d83"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "1f706325fa42194cc078df2c4ad95fc5064b5ddda7a2c7d27676867dff653c1f"
    sha256 cellar: :any,                 x86_64_linux:  "2ba3149bef64ec80274d0c9f138a0304a4dfa0851cf339acfb0f9cf323e1c3c0"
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
