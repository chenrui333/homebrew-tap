class RevancedCli < Formula
  desc "CLI for Revanced"
  homepage "https://revanced.app/"
  url "https://github.com/ReVanced/revanced-cli/releases/download/v6.0.0/revanced-cli-6.0.0-all.jar"
  sha256 "c25549bc17d59d2eb94fa5f86e60e9b77a02772ca88f7050f8f1276f923a9958"
  license "GPL-3.0-only"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6dab7fa7313784fd84de6d31f443dfe2fae4012be7ff07f1fd16b8a42e3c99d4"
    sha256 cellar: :any_skip_relocation, all: "44119fa8fc06af8558e6606277f103a8102459e3e34ee572c3715abbd10a04b8"
  end

  depends_on "openjdk"

  resource "license" do
    url "https://raw.githubusercontent.com/ReVanced/revanced-cli/refs/tags/v6.0.0/LICENSE"
    sha256 "3972dc9744f6499f0f9b2dbf76696f2ae7ad8af9b23dde66d6af86c9dfb36986"

    livecheck do
      formula :parent
    end
  end

  deny_network_access!

  def install
    libexec.install "revanced-cli-#{version}-all.jar" => "revanced-cli.jar"
    bin.write_jar_script libexec/"revanced-cli.jar", "revanced-cli"
    resource("license").stage { prefix.install "LICENSE" }
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/revanced-cli --version")

    # A real patch bundle would be downloaded at test time; check the CLI's local bundle handling instead.
    (testpath/"bad.rvp").write "not a patch bundle"
    output = shell_output("#{bin}/revanced-cli list-patches -b -p #{testpath}/bad.rvp 2>&1", 1)
    assert_match "zip END header not found", output

    output = shell_output("#{bin}/revanced-cli list-patches -p #{testpath}/bad.rvp 2>&1", 2)
    assert_match "Missing required argument(s)", output
  end
end
