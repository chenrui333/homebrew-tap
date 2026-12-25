class Omm < Formula
  desc "Keyboard-driven task manager for the terminal"
  homepage "https://github.com/dhth/omm"
  url "https://github.com/dhth/omm/archive/refs/tags/v0.7.0.tar.gz"
  sha256 "92d4d36f13c40fd3b14dc4dde00d0edccdc816706c2238c3429a2a1f2be30842"
  license "MIT"
  head "https://github.com/dhth/omm.git", branch: "main"

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/omm --version")

    system bin/"omm", "--db-path", "tasks.db", "Review the changelog"
    assert_equal "Review the changelog\n", shell_output("#{bin}/omm tasks --db-path tasks.db")
    assert_match "nothing to import", pipe_output("#{bin}/omm import --db-path tasks.db 2>&1", "\n", 1)
  end
end
