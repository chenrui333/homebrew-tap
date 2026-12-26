class Dte < Formula
  desc "Small and easy to use console text editor"
  homepage "https://craigbarnes.gitlab.io/dte/"
  url "https://github.com/craigbarnes/dte/releases/download/v1.11.1/dte-1.11.1.tar.gz"
  mirror "https://craigbarnes.gitlab.io/dist/dte/dte-1.11.1.tar.gz"
  sha256 "3d7d0d375fd31906ed436de20161dddc42d97f969a93d22b02aecfc3451e6c39"
  license "GPL-2.0-only"
  head "https://gitlab.com/craigbarnes/dte.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "977f5bf4be5e5297e0407ffc7cf47812c71c4ebb4c40c0bedf955112dedb577b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "faafc8c2fe851539236fb38f4d94490c6af5ea59cd0f782a41f21f8421ab40ee"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "bc7cdf0ecd2877dc3707817a4e1730a4d5e09ee7c7c8751dab8fbc133105729a"
    sha256 cellar: :any,                 arm64_linux:   "42fe9c8e57719de735a8b0ebaf635dda99f7cdef9ab7d4cbaabb6b7582a28731"
    sha256 cellar: :any,                 x86_64_linux:  "b559354cd7ac7ccf0063b0a4907fd498208926e80b2e537342f35f9fd027cb68"
  end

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
