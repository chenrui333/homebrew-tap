class Notox < Formula
  desc "Clean up file names with unsafe or non-ASCII characters"
  homepage "https://github.com/Its-Just-Nans/notox"
  url "https://github.com/Its-Just-Nans/notox/archive/refs/tags/1.5.0.tar.gz"
  sha256 "4af84620290a216c18d03b9c8f2cb8cf4eff9909f32d0cd67dbca3b1b92079ec"
  license "MIT"
  head "https://github.com/Its-Just-Nans/notox.git", branch: "main"

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # Upstream exits with status 1 after printing the version.
    assert_match version.to_s, shell_output("#{bin}/notox --version", 1)

    touch "my file.txt"
    change = { "path" => "my file.txt", "modified" => "my_file.txt", "error" => "dry-run" }
    assert_equal [change], JSON.parse(shell_output("#{bin}/notox --json 'my file.txt'"))
    assert_path_exists testpath/"my file.txt"

    system bin/"notox", "--do", "my file.txt"
    assert_path_exists testpath/"my_file.txt"
    refute_path_exists testpath/"my file.txt"
  end
end
