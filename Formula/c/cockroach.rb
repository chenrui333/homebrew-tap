class Cockroach < Formula
  desc "Distributed SQL database"
  homepage "https://www.cockroachlabs.com"
  url "https://binaries.cockroachdb.com/cockroach-v19.1.11.src.tgz"
  sha256 "9c6d93b0560ad53d2c8699b523849f30ddd5250807fdfa2def09442542ec624d"
  license "Apache-2.0"
  head "https://github.com/cockroachdb/cockroach.git", branch: "master"

  # Stay on 19.1, the last release line under the Apache-2.0 license.
  livecheck do
    url :head
    regex(/^v?(19\.1(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e7ff60f49d6ee2c15c10ebebe1ae119e961092def8c6f5ab8b422cd5d5ac39c9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a52c95a2930c47717e7d48a6a09638379696bedf06f2ddd170297ee4166994bd"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:  "3dabb8a366d155ad19ebaaa6a408f1c8df979401285fbfd568faa98668792be1"
    sha256                               x86_64_linux:  "f6c35960e7a574aeb35c4ef4328e8cfbad3db18b6a477af926d28c7d76faee02"
  end

  depends_on "autoconf" => :build
  depends_on "cmake" => :build
  # CockroachDB 19.1 vendored go-libedit references runtime.sigtramp, which Go 1.27 rejects.
  depends_on "go@1.26" => :build
  depends_on "make" => :build
  depends_on "xz" => :build

  on_linux do
    depends_on arch: :x86_64 # The OSS build has not been tried on Linux ARM
    depends_on "ncurses"
  end

  deny_network_access!

  def install
    # The GNU Make that ships with macOS Mojave (v3.81 at the time of writing) has a bug
    # that causes it to loop infinitely when trying to build cockroach. Use
    # the more up-to-date make that Homebrew provides.
    ENV.prepend_path "PATH", formula_opt_libexec("make")/"gnubin"
    ENV.append_to_cflags "-fcommon" if OS.linux?

    # Current compilers emit warnings that old RocksDB promoted to hard errors.
    patch = <<~PATCH
      253c253
      <     set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -Werror")
      ---
      >     set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS}")
    PATCH
    patchfile = Tempfile.new("patch")
    begin
      patchfile.write(patch)
      patchfile.close
      system "patch", "src/github.com/cockroachdb/cockroach/c-deps/rocksdb/CMakeLists.txt", patchfile.path
    ensure
      patchfile.unlink
    end

    inreplace "src/github.com/cockroachdb/cockroach/c-deps/protobuf/cmake/CMakeLists.txt",
              "cmake_minimum_required(VERSION 3.1.3)",
              "cmake_minimum_required(VERSION 3.5)"
    inreplace "src/github.com/cockroachdb/cockroach/c-deps/snappy/CMakeLists.txt",
              "cmake_minimum_required(VERSION 3.1)",
              "cmake_minimum_required(VERSION 3.5)"
    inreplace "src/github.com/cockroachdb/cockroach/c-deps/rocksdb/CMakeLists.txt",
              "cmake_minimum_required(VERSION 2.8.12)",
              "cmake_minimum_required(VERSION 3.5)"
    inreplace "src/github.com/cockroachdb/cockroach/c-deps/rocksdb/CMakeLists.txt",
              "if(CMAKE_SYSTEM_PROCESSOR MATCHES arm)",
              "if(CMAKE_SYSTEM_PROCESSOR MATCHES arm AND CMAKE_OSX_SYSROOT MATCHES \"iphone\")"
    inreplace "src/github.com/cockroachdb/cockroach/c-deps/rocksdb/util/autovector.h" do |s|
      s.gsub! "const_reference operator*() const", "reference operator*() const"
      s.gsub! "const_pointer operator->() const", "pointer operator->() const"
    end
    inreplace "src/github.com/cockroachdb/cockroach/c-deps/rocksdb/db/compaction_iteration_stats.h",
              "#pragma once",
              "#pragma once\n\n#include <stdint.h>"
    inreplace "src/github.com/cockroachdb/cockroach/c-deps/rocksdb/table/data_block_hash_index.h",
              "#pragma once",
              "#pragma once\n\n#include <stdint.h>"
    inreplace "src/github.com/cockroachdb/cockroach/c-deps/rocksdb/util/string_util.h",
              "#pragma once",
              "#pragma once\n\n#include <stdint.h>"
    inreplace "src/github.com/cockroachdb/cockroach/c-deps/rocksdb/include/rocksdb/utilities/checkpoint.h",
              "#pragma once",
              "#pragma once\n\n#include <stdint.h>"
    inreplace "src/github.com/cockroachdb/cockroach/c-deps/libroach/CMakeLists.txt",
              "cmake_minimum_required(VERSION 3.3 FATAL_ERROR)",
              "cmake_minimum_required(VERSION 3.5)"
    inreplace "src/github.com/cockroachdb/cockroach/c-deps/googletest/googletest/CMakeLists.txt",
              "cmake_minimum_required(VERSION 2.6.4)",
              "cmake_minimum_required(VERSION 3.5)"
    inreplace "src/github.com/cockroachdb/cockroach/vendor/github.com/knz/strtime/bsdshim.h",
              "#include <time.h>\n\n#define locale_t int",
              "#include <time.h>\n#include <locale.h>\n\n#define locale_t int"
    inreplace "src/github.com/cockroachdb/cockroach/vendor/github.com/knz/strtime/gmtime_r.c",
              "static void\ntimesub(timep, offset, tmp)\nconst time_t * const\t\t\ttimep;\n" \
              "const long\t\t\t\toffset;\nstruct mytm * const\t\ttmp;\n{\n",
              "static void\ntimesub(const time_t * const timep, const long offset, struct mytm * const tmp)\n{\n"
    syscall_glob = "src/github.com/cockroachdb/cockroach/vendor/golang.org/x/sys/unix/" \
                   "zsyscall_darwin_*.go"
    linkname_re = %r{
      ^func\ (libc_\w+)_trampoline\(\)\n\n
      //go:linkname\ [^\n]+\n
      (//go:cgo_import_dynamic\ [^\n]+)
    }x
    Pathname.glob(syscall_glob).each do |syscall_file|
      inreplace syscall_file do |s|
        s.gsub!(/funcPC\((libc_\w+)_trampoline\)/, "\\1_trampoline_addr", audit_result: false)
        s.gsub!(linkname_re, "var \\1_trampoline_addr uintptr\n\n\\2", audit_result: false)
      end
    end
    xsys_dir = Pathname("src/github.com/cockroachdb/cockroach/vendor/golang.org/x/sys/unix")
    go_xsys_dir = formula_opt_libexec("go@1.26")/"src/cmd/vendor/golang.org/x/sys/unix"
    %w[amd64 arm64].each do |arch|
      cp go_xsys_dir/"zsyscall_darwin_#{arch}.s", xsys_dir/"zsyscall_darwin_#{arch}.s"
    end
    process_dir = Pathname("src/github.com/cockroachdb/cockroach/vendor/github.com/shirou/gopsutil/process")
    cp process_dir/"process_darwin_amd64.go", process_dir/"process_darwin_arm64.go"
    host_dir = Pathname("src/github.com/cockroachdb/cockroach/vendor/github.com/shirou/gopsutil/host")
    cp host_dir/"host_darwin_amd64.go", host_dir/"host_darwin_arm64.go"
    inreplace "src/github.com/cockroachdb/cockroach/vendor/github.com/knz/go-libedit/unix/sigtramp/sigtramp_other.go",
              "// +build !darwin !amd64",
              "//go:build !darwin\n// +build !darwin"

    # Ensure that go modules are not used as cockroachdb does not support them.
    ENV["GO111MODULE"] = "off"
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    # Build only the OSS components. `make install` would build and install the
    # full version, which contains code under the Cockroach Community License.
    system "make", "buildoss", "BUILDTYPE=release"
    bin.install "src/github.com/cockroachdb/cockroach/cockroachoss" => "cockroach"
  end

  def caveats
    <<~EOS
      For local development only, this formula ships a launchd configuration to
      start a single-node cluster that stores its data under:
        #{var}/cockroach/
      Instead of the default port of 8080, the node serves its admin UI at:
        #{Formatter.url("http://localhost:26256")}

      Do NOT use this cluster to store data you care about; it runs in insecure
      mode and may expose data publicly in e.g. a DNS rebinding attack. To run
      CockroachDB securely, please see:
        #{Formatter.url("https://www.cockroachlabs.com/docs/secure-a-cluster.html")}

      Due to a license change, the cockroach package in homebrew-core will no
      longer be updated when CockroachDB 19.2 is released. Please switch to
      https://github.com/cockroachdb/homebrew-tap instead.
    EOS
  end

  service do
    run [
      opt_bin/"cockroach",
      "start",
      "--store=#{var}/cockroach/",
      "--http-port=26256",
      "--insecure",
      "--host=localhost",
    ]
    working_dir var
    keep_alive true
  end

  test do
    output = shell_output("#{bin}/cockroach version")
    assert_match version.to_s, output
    assert_match(/^Distribution: OSS$/, output)

    key = testpath/"store.key"
    output = shell_output("#{bin}/cockroach gen encryption-key #{key} --size=128")
    assert_match "successfully created AES-128 key", output
    assert_equal 48, key.size
    assert_equal 0600, key.stat.mode & 0777
  end
end
