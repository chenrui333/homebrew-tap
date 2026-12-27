class ContinueCli < Formula
  desc "AI coding assistant for the terminal"
  homepage "https://continue.dev/"
  url "https://registry.npmjs.org/@continuedev/cli/-/cli-1.5.47.tgz"
  sha256 "bcf43fd5db041dbff4ee2eb9639a8cc732eba5d7f5ea137c0ef2025976fa3724"
  license "Apache-2.0"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "efc1b1e424da7132e439a37e88077a87bf19a2d5688835529a1d9cb781a2a793"
    sha256 cellar: :any, arm64_tahoe:   "e8c618bac76c44a06ffb88ffa34784ff887a661b73296f31cf77eb07f0c27e3b"
    sha256 cellar: :any, arm64_sequoia: "e8c618bac76c44a06ffb88ffa34784ff887a661b73296f31cf77eb07f0c27e3b"
    sha256 cellar: :any, arm64_linux:   "3b4add133fca6891ed36478fb9e44b7fe8ee65295e7bdd1135e538af25e578af"
    sha256 cellar: :any, x86_64_linux:  "fb0574beb7c7f28f0482181c993b6f455f268ca53e59949407819f9f508a3a46"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", "--global", "--prefix", buildpath/"npm-fetch",
                             *std_npm_args(prefix: false), cached_download
  end

  def install
    rm_r "npm-fetch"
    system "npm", "install", "--offline", "--global", "--prefix", libexec,
                             *std_npm_args(prefix: false), cached_download
    bin.install_symlink libexec/"bin/cn"

    # Leave updates to Homebrew unless the user turns on automatic updates in the settings.
    inreplace libexec/"lib/node_modules/@continuedev/cli/dist/index.js",
              '.get("autoUpdateCli")??!0', '.get("autoUpdateCli")??!1'
  end

  test do
    ENV["CONTINUE_GLOBAL_DIR"] = testpath/".continue"
    sessions = testpath/".continue/sessions"
    sessions.mkpath
    metadata = { sessionId: "brew-test", title: "Homebrew session", workspaceDirectory: testpath.to_s }
    (sessions/"sessions.json").write JSON.generate([metadata])
    history = [{ message: { role: "user", content: "Offline fixture" } }]
    (sessions/"brew-test.json").write JSON.generate(metadata.merge(history:))

    entries = JSON.parse(shell_output("#{bin}/cn ls --json")).fetch("sessions")
    assert_equal [["brew-test", "Homebrew session", "Offline fixture"]],
                 entries.map { |session| session.values_at("id", "title", "firstUserMessage") }
  end
end
