class Pgboxdb < Formula
  desc "Lightweight PostgreSQL-compatible runtime for disposable databases"
  homepage "https://pgboxdb.com/"
  url "https://github.com/pgrundev/pgboxdb/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "4485b497303f857ac56bdfeb1819b21e0d4a773f501603261bc87d397bc0ec2e"
  license "AGPL-3.0-only"
  head "https://github.com/pgrundev/pgboxdb.git", branch: "main"

  depends_on "pkgconf" => :build
  depends_on "postgresql@18" => :build
  depends_on "rust" => :build
  depends_on "libpq" => :test
  depends_on "abseil"
  depends_on "openssl@4"
  depends_on "re2"

  on_macos do
    depends_on arch: :arm64
  end

  # The test connects to the packaged engine over loopback TCP.
  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["CARGO_TARGET_DIR"] = buildpath/"target"
    staged = buildpath/"staged"
    system "cargo", "install", *std_cargo_args(path: "crates/backend/main/main_main", root: staged)
    system "cargo", "install", *std_cargo_args(path: "crates/bin/pgboxdb", root: staged)
    staged_share = (buildpath/"target/release").glob("{,build/}share/extension").fetch(0).dirname
    system "sh", "dist/assemble.sh", "--out", buildpath/"dist-output", "--version", version.to_s,
                 "--pg-bindir", formula_opt_bin("postgresql@18"), "--engine", staged/"bin/postgres",
                 "--pgboxdb", staged/"bin/pgboxdb", "--staged-share", staged_share
    bundle = (buildpath/"dist-output").glob("pgboxdb-*/").fetch(0)
    libexec.install bundle/"bin", bundle/"share"
    pkgshare.install bundle/"NOTICE", bundle/"THIRD-PARTY-LICENSES.md"
    bin.install_symlink libexec/"bin/pgboxdb"
  end

  service do
    run [opt_bin/"pgboxdb", "serve"]
    keep_alive true
  end

  test do
    require "open3"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/pgboxdb --version")
    port = free_port.to_s
    data = testpath/"data"
    cp_r libexec/"share/pgboxdb/base-cluster", data
    data.chmod 0700
    (data/"postgresql.conf").write <<~CONF
      listen_addresses = '127.0.0.1'
      port = #{port}
      unix_socket_directories = ''
      io_method = 'sync'
    CONF
    (data/"pg_hba.conf").write "host all all 127.0.0.1/32 trust\n"
    (data/"pg_ident.conf").write ""
    ENV["PGRUST_PGSHAREDIR"] = libexec/"share"
    ENV["PGRUST_TZDIR"] = libexec/"share/timezone"

    # `pgboxdb init` uses a Unix socket, which the macOS test sandbox denies.
    client = formula_opt_bin("libpq")
    connection = ["-h", "127.0.0.1", "-p", port, "-U", "postgres", "-d", "postgres"]
    with_test_process(libexec/"bin/postgres", "-D", data, signal: "INT") do
      Timeout.timeout(10) do
        sleep 0.2 until quiet_system(client/"pg_isready", *connection, "-t", "1")
      end
      sql = "SELECT current_database(), 'pgbox42' ~ '^pgbox[0-9]+$'"
      output, status = Open3.capture2(client/"psql", *connection, "-XAt", "-v", "ON_ERROR_STOP=1", "-c", sql)
      assert_predicate status, :success?
      assert_equal "postgres|t", output.strip
    end
  end
end
