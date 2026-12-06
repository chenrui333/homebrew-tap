class Starpls < Formula
  desc "Language server for Starlark"
  homepage "https://github.com/withered-magic/starpls"
  url "https://github.com/withered-magic/starpls/archive/refs/tags/v0.1.22.tar.gz"
  sha256 "896927a2ee482da3b781645c58237b771e956a67b6008fe9db94032f468e3fb5"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/withered-magic/starpls.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0d742439f69b9494e6aec41fc90e115d2a108f5cbf2d82f47749204e15a2a1da"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "3e7030d8c5848ca8996a02f7c4462ac9b65c5065a31cbb104e128b5b6a6bae40"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "443e735ec60fa7439bbf09337e7d8279752c37a57d445a4b204395e791029b09"
    sha256 cellar: :any,                 arm64_linux:   "02b4fa536815abcfece0a68b6d87f00a3428d23437a87f0069001096a859348f"
    sha256 cellar: :any,                 x86_64_linux:  "d84ebdd79bf620afe9f57989361c07bfd6ed0707de8c217a853eb674d67c72df"
  end

  depends_on "protobuf" => :build
  depends_on "rust" => :build
  # Bazel 8 fetches external rules even for an empty legacy workspace.
  depends_on "bazel@7" => :test

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/starpls")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/starpls version")

    ENV.prepend_path "PATH", formula_opt_bin("bazel@7")
    (testpath/"WORKSPACE").write("")
    # Keep Bazel in-process and avoid fetching external modules for this workspace.
    (testpath/".bazelrc").open("a") do |f|
      f.puts "\nstartup --batch", "common --noenable_bzlmod --repository_disable_download"
    end
    (testpath/"example.star").write "result = missing_name\n"
    assert_match '"missing_name" is not defined', shell_output("#{bin}/starpls check example.star", 1)
  end
end
