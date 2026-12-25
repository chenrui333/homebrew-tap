# framework: cobra
class Togo < Formula
  desc "Fast and simple terminal-based task and todo manager"
  homepage "https://github.com/prime-run/togo"
  url "https://github.com/prime-run/togo/archive/refs/tags/v2.0.0.tar.gz"
  sha256 "a56e01b1e5f06b4ffad2e1cc9bbc41d9671950f2981c8a5fd279d5fd5393bbbe"
  license "MIT"
  head "https://github.com/prime-run/togo.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "85a30a8cfc689a7c22f5252f114e1c950ef7a37fb32918e972aeb0d51863e46d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "3de53453cb98a21b341c76163b0de2d3c6fd944c232ea6fdad10dd03f8e1a709"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3de53453cb98a21b341c76163b0de2d3c6fd944c232ea6fdad10dd03f8e1a709"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d6c0cdad1c5b2da90083eaa369216969e9b39983da6a52c61598c260d2f4b521"
    sha256 cellar: :any,                 x86_64_linux:  "552b75d430b44fb485a7c108f4353c8407ba49537987bba8f8ed03b68ed1cc1a"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
    generate_completions_from_executable(bin/"togo", shell_parameter_format: :cobra)
  end

  test do
    require "json"

    init_output = shell_output("#{bin}/togo init")
    assert_match "Initialized project storage in:", init_output

    add_output = shell_output("#{bin}/togo --source project add \"write docs\"")
    assert_match "Todo added successfully", add_output

    add_output = shell_output("#{bin}/togo --source project add \"ship formula\"")
    assert_match "Todo added successfully", add_output

    todo_path = testpath/".togo.json"
    assert_path_exists todo_path

    todos = JSON.parse(todo_path.read)
    assert_equal 2, todos["todos"].length
    assert_equal "write docs", todos["todos"][0]["title"]
    assert_equal false, todos["todos"][0]["completed"]
    assert_equal "ship formula", todos["todos"][1]["title"]
    assert_equal 3, todos["next_id"]
  end
end
