class Wikiman < Formula
  desc "Offline search engine for manual pages and distribution wikis"
  homepage "https://github.com/filiparag/wikiman"
  url "https://github.com/filiparag/wikiman/archive/refs/tags/2.14.1.tar.gz"
  sha256 "5a8964b3200c7f9d1c05555fff81fc90f76e0624de7f1d14628933f3480333cb"
  license "MIT"
  head "https://github.com/filiparag/wikiman.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8ea3445cd12eff11292a8b0437b24796519bee7d89610fbab3574f388da78452"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b5ed214f699696360540d352e26443d779fabf4a26f423d3c7ad9730e9c9de95"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b5ed214f699696360540d352e26443d779fabf4a26f423d3c7ad9730e9c9de95"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "c436e225474eab06b140e02e897805160fb71d148a85c93ba8b6b9b15815d728"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "c436e225474eab06b140e02e897805160fb71d148a85c93ba8b6b9b15815d728"
  end

  depends_on "fzf"
  depends_on "gawk"
  depends_on "parallel"
  depends_on "ripgrep"
  depends_on "w3m"

  on_macos do
    depends_on "findutils"
  end

  on_linux do
    depends_on "man-db"
  end

  deny_network_access!

  def install
    inreplace "wikiman.sh" do |s|
      # Upstream only accepts `/usr`, `/usr/local` and `~/.local` as installation prefixes.
      s.gsub!(/^\tcase "\$\(dirname "\$0"\)" in\n.*?^\tesac\n/m, <<-SH)
	conf_sys_usr='#{HOMEBREW_PREFIX}'
	conf_sys_etc='#{etc}'
      SH
      s.gsub! "$conf_sys_usr/share/wikiman", opt_pkgshare.to_s
      # The search modules use regular expressions that only GNU awk supports.
      s.gsub! "conf_awk='awk'", "conf_awk='gawk'"
      # `man-db` only links its commands with a `g` prefix.
      s.sub! "#!/bin/sh\n", "#!/bin/sh\nPATH=\"$PATH:#{formula_opt_libexec("man-db")}/bin\"\n" if OS.linux?
    end

    bin.install "wikiman.sh" => "wikiman"
    pkgshare.install "sources", "widgets"
    etc.install "wikiman.conf"
    man1.install "wikiman.1.man" => "wikiman.1"
    bash_completion.install "completions/completions.bash" => "wikiman"
    fish_completion.install "completions/completions.fish" => "wikiman.fish"
    zsh_completion.install "completions/completions.zsh" => "_wikiman"
  end

  def caveats
    <<~EOS
      Optional documentation sources (ArchWiki, tldr pages, ...) are read from:
        #{HOMEBREW_PREFIX}/share/doc
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/wikiman -v")

    ENV["MANPATH"] = testpath/"man"
    page = testpath/"man/man1/brewtest.1"
    page.write ".TH BREWTEST 1\n"
    system "gzip", page
    output = shell_output("#{bin}/wikiman -s man -q -R brewtest")
    assert_match "brewtest (1)\ten\tman\t#{page}.gz", output
  end
end
