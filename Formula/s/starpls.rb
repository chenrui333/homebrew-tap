class Starpls < Formula
  desc "Language server for Starlark"
  homepage "https://github.com/withered-magic/starpls"
  url "https://github.com/withered-magic/starpls/archive/refs/tags/v0.1.22.tar.gz"
  sha256 "896927a2ee482da3b781645c58237b771e956a67b6008fe9db94032f468e3fb5"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/withered-magic/starpls.git", branch: "main"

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
