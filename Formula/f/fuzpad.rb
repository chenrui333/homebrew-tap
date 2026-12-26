class Fuzpad < Formula
  desc "Minimal note manager powered by fzf"
  homepage "https://github.com/JianZcar/FuzPad"
  url "https://github.com/JianZcar/FuzPad/archive/refs/tags/2.05.00.tar.gz"
  sha256 "0fd052ac62c6e7ebb712aa3a8b64d6ece99837680358463b968204b2f358d867"
  license "GPL-3.0-only"
  head "https://github.com/JianZcar/FuzPad.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f0d3772670271949e8067bfe9b8ef3b8b7b11bd9e878a8842a744bee7af45e39"
    sha256 cellar: :any_skip_relocation, all: "81e97c376b5057bed4cb9a811f8e15950dc176f1bf5e8f26724f4f2a3e3930a7"
  end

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
