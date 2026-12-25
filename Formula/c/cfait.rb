class Cfait < Formula
  desc "Offline-first terminal task manager with CalDAV sync"
  homepage "https://codeberg.org/trougnouf/cfait"
  url "https://codeberg.org/trougnouf/cfait/archive/v1.2.3.tar.gz"
  sha256 "8f0ef640013661f2e9bce8e209f4945d6b69cd0a51d955774aed13450ee68243"
  license "GPL-3.0-or-later"
  head "https://codeberg.org/trougnouf/cfait.git", branch: "master"

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cfait --version")

    cfait = "#{bin}/cfait --root #{testpath}/cfait"
    system "#{cfait} add --no-wait 'Taste the stout' '#homebrew'"
    output = shell_output("#{cfait} list")
    assert_match "Taste the stout", output
    assert_match "#homebrew", output
  end
end
