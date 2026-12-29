class Sig < Formula
  desc "Solana validator client implementation written in Zig"
  homepage "https://syndica.io/sig"
  # zig 0.13 pr, https://github.com/Syndica/sig/pull/166
  url "https://github.com/Syndica/sig/archive/5ddea9054ded6282af31a40d0313e8e13a72b3a7.tar.gz" # for zig 0.13.0
  version "0.2.0"
  sha256 "a8d71e20a06fe15dbbcecf9f430a8e02f30eedbeb19d966db568255b5c426f66"
  license "Apache-2.0"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d17d568a7569b83c4c330e23654816ea82d25e6636071d35fca2d191962f6bee"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4cb60c1309fdb5d73b83f8cb3fcac15cbd5370ff67010344b3517b90ff6b93cf"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "e5079fe2cad2739766d9ad718d93e7851f3dd96672832fef136e05bc5f4a67d3"
  end

  depends_on "zig@0.13" => :build

  deny_network_access!

  def fetch
    configure_zig_sdk
    system "zig", "build", "--fetch"
    # `zig build --fetch` does not descend into dependencies' own build.zig.zon files.
    cache = Pathname(ENV.fetch("ZIG_GLOBAL_CACHE_DIR"))
    fetched = []
    loop do
      urls = cache.glob("p/*/build.zig.zon").flat_map { |zon| zon.read.scan(/\.url = "([^"]+)"/).flatten }
      urls = urls.uniq - fetched
      break if urls.empty?

      urls.each { |url| system "zig", "fetch", url }
      fetched += urls
    end
  end

  def install
    configure_zig_sdk
    system "zig", "build", *std_zig_args(release_mode: :safe)
    # The build also installs its test, fuzz and benchmark programs.
    rm [bin/"benchmark", bin/"fuzz", bin/"test"]
  end

  def configure_zig_sdk
    on_macos do
      developer_dir = buildpath/"CommandLineTools"
      (developer_dir/"SDKs").mkpath
      (developer_dir/"usr").make_symlink "#{MacOS::CLT::PKG_PATH}/usr" unless (developer_dir/"usr").exist?
      ENV["DEVELOPER_DIR"] = developer_dir.to_s
      ENV["HOMEBREW_DEVELOPER_DIR"] = developer_dir.to_s
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sig --help")
    # Identity: 5W9ZHG5hsp1UzQ47ANCWG6pDiD7LqyWetZhsZjwQTYX6
    assert_match(/Identity: \w{43}/, shell_output("#{bin}/sig identity 2>&1"))
  end
end
