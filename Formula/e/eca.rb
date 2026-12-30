class Eca < Formula
  desc "Editor-agnostic AI pair programming assistant"
  homepage "https://eca.dev/"
  url "https://github.com/editor-code-assistant/eca/archive/refs/tags/0.184.2.tar.gz"
  sha256 "4cf08a59de0d93792d4aab3e3bd47388b051a30e3363badfdd5a57e5e1944aff"
  license "Apache-2.0"
  version_scheme 1
  head "https://github.com/editor-code-assistant/eca.git", branch: "master"

  # The stray tag `141.0` sorts above every real version.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c1c2a19e683ae4ff6a7e9401ae9d43d38d25f97e8728cce3042ab772d0a91f3b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7d9f208347eef7a883ae43adf6d6eb8166cbeee773ac272b7b47fc4de93cca3f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4a56db7664be5cc1b8c47df8755636dfad9508138bcc2da3dcfbde9fdae76cf6"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "5fc6a0271bef87860a41f6fcdbb1bf45c8b74e3b5e17994e30de4c292dfa3ef8"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "68cb99d5ef526f07c86c2af196d42496af66cab55238b95796c0d76f6eba5205"
  end

  depends_on "clojure" => :build
  depends_on "openjdk"

  deny_network_access!

  def fetch
    system "clojure", "-P", "-T:build"
    # The `clojure` command and the older `tools.build` name repositories differently in Maven's cache.
    # Resolve the packages with `tools.build`, or the offline build tries to download them again.
    system "clojure", "-M:build", "-e", "(require '[clojure.tools.build.api :as b])",
           "-e", '(some? (b/create-basis {:project "deps.edn" :aliases [:native]}))'
  end

  def install
    system "clojure", "-T:build", "prod-jar"
    libexec.install "target/eca.jar"
    (bin/"eca").write <<~SH
      #!/bin/bash
      exec "#{formula_opt_bin("openjdk")}/java" -jar "#{libexec}/eca.jar" "$@"
    SH
    chmod 0755, bin/"eca"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/eca --version")
    # ECA's legacy chat cache uses Transit JSON, including keyword map keys.
    (testpath/"db.transit.json").write <<~JSON
      ["^ ","~:version",6,"~:chats",["^ ","brew-chat",["^ ","~:title","Offline chat","~:status","~:idle","~:model","test/model","~:created-at",0,"~:updated-at",0,"~:user-prompt-count",1,"~:messages",[["^ ","~:role","user","~:content","Hello Homebrew","~:content-id","m1","~:created-at",0]]]]]
    JSON
    output = shell_output("#{bin}/eca read-chat --db-cache-path #{testpath}/db.transit.json")
    chat = JSON.parse(output)
    assert_equal "brew-chat", chat.fetch("id")
    assert_equal "Offline chat", chat.fetch("title")
    output = shell_output("#{bin}/eca read-chat --db-cache-path #{testpath}/db.transit.json --chat-id brew-chat")
    assert_equal "Hello Homebrew", JSON.parse(output).fetch("content")
  end
end
