class Tufw < Formula
  desc "Terminal UI for ufw"
  homepage "https://github.com/peltho/tufw"
  url "https://github.com/peltho/tufw/archive/refs/tags/v0.2.8.tar.gz"
  sha256 "ad4693be3ddd0e27d4329401ad1e10f66188c7388688b05fa62c71324efdd009"
  license "MIT"
  head "https://github.com/peltho/tufw.git", branch: "main"

  depends_on "go" => :build
  depends_on :linux

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/tufw"
  end

  def caveats
    <<~EOS
      tufw needs the ufw package from your Linux distribution and must run as root:
        sudo #{opt_bin}/tufw
    EOS
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    # Stand in for root and the system ufw so the startup checks pass.
    (testpath/"id").write <<~SH
      #!/bin/sh
      echo 0
    SH
    (testpath/"ufw").write <<~SH
      #!/bin/sh
      echo "$@" >> "#{testpath}/ufw.log"
      echo "Status: active"
    SH
    chmod 0755, [testpath/"id", testpath/"ufw"]
    ENV.prepend_path "PATH", testpath

    output = shell_output("#{bin}/tufw -color purple 2>&1", 1)
    assert_match "Invalid color: purple. Allowed values are red, green, blue.", output
    assert_equal "status\n", (testpath/"ufw.log").read
  end
end
