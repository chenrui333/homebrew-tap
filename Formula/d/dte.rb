class Dte < Formula
  desc "Small and easy to use console text editor"
  homepage "https://craigbarnes.gitlab.io/dte/"
  url "https://github.com/craigbarnes/dte/releases/download/v1.11.1/dte-1.11.1.tar.gz"
  mirror "https://craigbarnes.gitlab.io/dist/dte/dte-1.11.1.tar.gz"
  sha256 "3d7d0d375fd31906ed436de20161dddc42d97f969a93d22b02aecfc3451e6c39"
  license "GPL-2.0-only"
  head "https://gitlab.com/craigbarnes/dte.git", branch: "master"

  on_macos do
    depends_on "make" => :build # needs GNU Make 4.0 or later
  end

  deny_network_access!

  def install
    make = OS.mac? ? "gmake" : "make"
    system make, "install", "prefix=#{prefix}", "bashcompletiondir=#{bash_completion}", "V=1"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dte -V")

    (testpath/"brew").write <<~EOS
      syntax brew

      state start code
          char # comment
          eat this

      state comment
          char "\\n" start
          eat this
    EOS
    assert_match "OK: loaded syntax 'brew' with 2 states", shell_output("#{bin}/dte -s brew")
  end
end
