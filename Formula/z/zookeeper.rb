class Zookeeper < Formula
  desc "Centralized server for distributed coordination of services"
  homepage "https://zookeeper.apache.org/"
  url "https://www.apache.org/dyn/closer.lua?path=zookeeper/zookeeper-3.9.7/apache-zookeeper-3.9.7.tar.gz"
  mirror "https://archive.apache.org/dist/zookeeper/zookeeper-3.9.7/apache-zookeeper-3.9.7.tar.gz"
  sha256 "43142998ccb71a65cb18a354d1086163da9217a71d39b7c0464be9de41a286b8"
  license "Apache-2.0"
  head "https://gitbox.apache.org/repos/asf/zookeeper.git", branch: "master"

  # This formula stays on 3.9 for JDK 21, but it needs that branch's security fixes.
  livecheck do
    url "https://archive.apache.org/dist/zookeeper/"
    regex(%r{href=["']?zookeeper[._-]v?(3\.9(?:\.\d+)+)/?["' >]}i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "95faa2abaf251407551368640d4a042883790802750f57674fc10197e33dee0d"
    sha256 cellar: :any, arm64_tahoe:   "765a0124c88641c1a696d110343bdadb95b88e66228f08ca0de1e188115a0aab"
    sha256 cellar: :any, arm64_sequoia: "e7016ce92c5db18b0997f7d0aca48b04803a609fa3c05d1ec550adee84c2781f"
    sha256 cellar: :any, arm64_linux:   "792d4ac819190c011604245a21f622a51af1c86266469be442ffef607f825711"
    sha256 cellar: :any, x86_64_linux:  "58d9c55d97ee01c9699acc4ef01c256668aac63748d42ef62a82d9ae55bee822"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "cppunit" => :build
  depends_on "libtool" => :build
  depends_on "maven" => :build
  depends_on "pkgconf" => :build

  depends_on "openjdk@21"
  depends_on "openssl@4"

  # Maven resolves plugins and artifacts for the full-build profile during packaging; go-offline does not cover them.
  allow_network_access! :build

  def install
    system "mvn", "install", "-Pfull-build", "-DskipTests", "-Dc-client-openssl=#{formula_opt_prefix("openssl@4")}"

    system "tar", "-xf", "zookeeper-assembly/target/apache-zookeeper-#{version}-bin.tar.gz"
    binpfx = "apache-zookeeper-#{version}-bin"
    libexec.install binpfx+"/bin", binpfx+"/lib", "zookeeper-contrib"
    rm(Dir["build-bin/bin/*.cmd"])

    system "tar", "-xf", "zookeeper-assembly/target/apache-zookeeper-#{version}-lib.tar.gz"
    libpfx = "apache-zookeeper-#{version}-lib"
    include.install Dir[libpfx+"/usr/include/*"]
    lib.install Dir[libpfx+"/usr/lib/*"]

    (var/"log/zookeeper").mkpath
    (var/"run/zookeeper/data").mkpath

    Pathname.glob("#{libexec}/bin/*.sh") do |path|
      next if path == libexec/"bin/zkEnv.sh"

      script_name = path.basename
      bin_name    = path.basename ".sh"
      (bin+bin_name).write <<~EOS
        #!/bin/bash
        export JAVA_HOME="${JAVA_HOME:-#{formula_opt_prefix("openjdk@21")}}"
        . "#{pkgetc}/defaults"
        exec "#{libexec}/bin/#{script_name}" "$@"
      EOS
    end

    (buildpath/"defaults").write <<~EOS
      [ -z "$ZOOCFGDIR" ] && export ZOOCFGDIR="#{pkgetc}"
    EOS
    cp "conf/logback.xml", "logback.xml"
    cp "conf/zoo_sample.cfg", "conf/zoo.cfg"
    inreplace "conf/zoo.cfg",
              /^dataDir=.*/, "dataDir=#{var}/run/zookeeper/data"
    pkgetc.install "conf/zoo.cfg", "defaults", "logback.xml"
    (pkgshare/"examples").install "conf/logback.xml", "conf/zoo_sample.cfg"
  end

  service do
    run [opt_bin/"zkServer", "start-foreground"]
    environment_variables SERVER_JVMFLAGS: "-Dapple.awt.UIElement=true"
    keep_alive successful_exit: false
    working_dir var
  end

  test do
    output = shell_output("#{bin}/zkServer -h 2>&1")
    assert_match "Using config: #{pkgetc}/zoo.cfg", output

    # The single-threaded C client only opens a connection when its event loop is driven.
    (testpath/"client.c").write <<~C
      #include <zookeeper/zookeeper.h>

      int main(void) {
        zhandle_t *client = zookeeper_init_ssl("127.0.0.1:2181", "ca,cert,key,password", NULL, 3000, NULL, NULL, 0);
        if (!client) return 1;
        int timeout = zoo_recv_timeout(client);
        return zookeeper_close(client) != ZOK || timeout != 3000;
      }
    C
    system ENV.cc, "client.c", "-DHAVE_OPENSSL_H", "-I#{include}", "-I#{formula_opt_include("openssl@4")}",
                   "-L#{lib}", "-lzookeeper_st", "-o", "client"
    system "./client"
  end
end
