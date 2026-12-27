class AtlassianCli < Formula
  desc "Command-line interface clients for Atlassian products and other providers"
  homepage "https://support.appfire.com/space/ACLI/60562669/Downloads"
  url "https://appfire.atlassian.net/wiki/download/attachments/60562669/acli-13.2.3-distribution.zip"
  sha256 "7b01c3746fa5168e8e4b36b93541ac1a5453a1e9f3e815a9d1a838b4c61bb610"
  license :cannot_represent

  livecheck do
    url "https://appfire.atlassian.net/wiki/rest/api/content/60562669/child/attachment?limit=200"
    regex(/acli[._-]v?(\d+(?:\.\d+)+)-distribution\.zip/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 1
    sha256 cellar: :any_skip_relocation, all: "f3d2fc8231d8ed47b439e1540ae989ceaac1904f0259be01e995c6af272d88c0"
  end

  depends_on "openjdk"

  deny_network_access!

  def install
    cli_dir = buildpath/"acli-#{version}"
    cd cli_dir if cli_dir.directory?

    inreplace "acli.sh" do |s|
      s.gsub! "find \"${directory}/lib\" -name 'acli-*.jar'", "find '#{share}/lib' -name 'acli-*.jar'"
      s.gsub! "java ${settings} -jar \"${cliJar}\" \"${@:1}\"",
              "'#{formula_opt_bin("openjdk")}/java' ${settings} -jar \"${cliJar}\" \"${@:1}\""
    end
    bin.install "acli.sh" => "acli"
    share.install "lib", "license"
  end

  test do
    assert_match "Client version: #{version},", shell_output("#{bin}/acli system --action getClientInfo")

    (testpath/"files/brew.txt").write "test"
    output = shell_output("#{bin}/acli system --action getFileList --directory #{testpath}/files")
    assert_match "1 files in list", output
    assert_match '"brew.txt"', output
  end
end
