class Fuzpad < Formula
  desc "Minimal note manager powered by fzf"
  homepage "https://github.com/JianZcar/FuzPad"
  url "https://github.com/JianZcar/FuzPad/archive/refs/tags/2.05.00.tar.gz"
  sha256 "0fd052ac62c6e7ebb712aa3a8b64d6ece99837680358463b968204b2f358d867"
  license "GPL-3.0-only"
  head "https://github.com/JianZcar/FuzPad.git", branch: "main"

  depends_on "bat"
  depends_on "fzf"

  deny_network_access!

  def install
    bin.install "bin/fuzpad"
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    # `fzf --filter` picks "New" without a terminal; the editor then switches the next choice to "Quit".
    (testpath/"fzf.opts").write "--filter=New\n"
    editor = testpath/"editor"
    editor.write <<~SH
      #!/bin/bash
      printf 'Brew note\\n#homebrew\\n' > "$1"
      printf '%s\\n' '--filter=Quit' > '#{testpath}/fzf.opts'
    SH
    editor.chmod 0755

    ENV["FZF_DEFAULT_OPTS_FILE"] = testpath/"fzf.opts"
    ENV["FUZPAD_DIR"] = testpath/"notes"
    ENV["FUZPAD_AUTO_GIT"] = "0"
    ENV["EDITOR"] = editor
    ENV["FUZPAD_DATE_TIME_FORMAT"] = "today"
    system bin/"fuzpad"

    assert_equal "Brew note\n#homebrew\n", (testpath/"notes/today.txt").read
  end
end
