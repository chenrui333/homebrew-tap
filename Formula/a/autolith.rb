class Autolith < Formula
  desc "Live, self-modifying Common Lisp coding agent"
  homepage "https://github.com/lambda-symbolics/autolith"
  url "https://github.com/lambda-symbolics/autolith/archive/refs/tags/v0.79.2.tar.gz"
  sha256 "fe4abda3de07ae35b0553efa2100fa60553c2f1bfeaf153fbb94c1ca465f9b04"
  # Autolith is ISC; the other entries cover bundled components.
  # COLL-Attribution, the notice-retention licence of most bundled Lisp libraries, has no SPDX identifier:
  # https://github.com/lambda-symbolics/argo/blob/f46d7804d404274c6fbdc7d6c94f70e95573d4d6/LICENSE.lisp
  license all_of: [
    "BSD-2-Clause", "BSD-3-Clause", "CC-BY-4.0", "CC0-1.0", "FSFAP", "ISC", "MIT",
    "OLDAP-2.8", "Unlicense", "WTFPL", "Xerox", "Zlib",
    { "GPL-2.0-only" => { with: "GCC-exception-2.0" } },
    { "LGPL-2.1-only" => { with: "LLGPL" } },
    :public_domain, :cannot_represent
  ]
  head "https://github.com/lambda-symbolics/autolith.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "1771df53e9260e9c5e32093c1bc14ba9373339dbc534ec4548db381059690900"
    sha256 cellar: :any, arm64_tahoe:   "bdc6acb860d1ed1e47a469425deb551b2bcfe5c1355d4bec787eacfb2aefdd61"
    sha256 cellar: :any, arm64_sequoia: "e7619721268bfde8e7f80511ad19798f1ca748d18d1068246e061f98689348fb"
    sha256 cellar: :any, arm64_linux:   "588e78d3eccdfdebd8fd43022d143591517201e5ab32aa69d0d3184dc3ddfa3c"
    sha256 cellar: :any, x86_64_linux:  "85b699fc5cf218d838aeec8a7e0b5c8fd9c3abfbea55804fed3d1e091aa3dc7b"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "sbcl" => :build
  depends_on "bash"
  depends_on "libffi"
  depends_on "libyaml"
  depends_on "onnxruntime"
  depends_on "openssl@4"
  depends_on "perl"

  on_linux do
    depends_on "bubblewrap"
    depends_on "zlib-ng-compat"
  end

  resource "sbcl-source" do
    url "https://downloads.sourceforge.net/project/sbcl/sbcl/2.6.10/sbcl-2.6.10-source.tar.bz2"
    sha256 "c23eac1d0aa9ae0add7eb741f3c91b816f5ce216147f37b99da1578e5261b17c"

    livecheck do
      url "https://raw.githubusercontent.com/lambda-symbolics/autolith/refs/tags/v#{LATEST_VERSION}/sbcl.version"
      regex(/^v?(\d+(?:\.\d+)+)$/i)
      strategy :page_match
    end
  end

  resource "qlot" do
    url "https://github.com/fukamachi/qlot/archive/refs/tags/1.8.4.tar.gz"
    sha256 "fcb8d8f1d45a22ea3b81c92be90f85d5cb299faf8faaa94b3dac0684f309a391"
  end

  # The bootstrap Quicklisp snapshot predates CL+SSL's OpenSSL 4 hostname and shutdown fixes.
  resource "cl+ssl" do
    url "https://github.com/cl-plus-ssl/cl-plus-ssl/archive/2f59226c91aa5667688d52dd60944a612ee688a1.tar.gz"
    sha256 "2524ab70ad26c032ccf70f0743ee69d86fb1617992a1194cab4901cb8f0db9f0"
  end

  resource "fff" do
    url "https://github.com/dmtrKovalenko/fff/archive/9a7b1c8fc1d20236a255bf3ddb24eeb761bd6bd9.tar.gz"
    version "9a7b1c8fc1d20236a255bf3ddb24eeb761bd6bd9"
    sha256 "9c571f3c6464a573d9aab83944052ca731e8c1f54ef0c5ee9d99bf4d3f565b96"

    livecheck do
      url "https://raw.githubusercontent.com/lambda-symbolics/autolith/refs/tags/v#{LATEST_VERSION}/native/fff/commit"
      regex(/^(\h{40})$/i)
      strategy :page_match
    end
  end

  resource "colorlisp" do
    url "https://github.com/lambda-symbolics/colorlisp/archive/f4420173bd1ac4c2810a9c0dd4ac8ec3c62f224e.tar.gz"
    version "f4420173bd1ac4c2810a9c0dd4ac8ec3c62f224e"
    sha256 "89756851c22ed74df1cbf0fc1d6ca021b0e55ef5a8a5fb3cf39ede11b5d1804c"

    livecheck do
      url "https://raw.githubusercontent.com/lambda-symbolics/autolith/refs/tags/v#{LATEST_VERSION}/qlfile"
      regex(/^git colorlisp \S+ :ref (\h{40})$/i)
      strategy :page_match
    end
  end

  resource "cl-exec-sandbox" do
    url "https://github.com/lambda-symbolics/cl-exec-sandbox/archive/f66a68297a856a8503c003782be2fbf4d4fb1319.tar.gz"
    version "f66a68297a856a8503c003782be2fbf4d4fb1319"
    sha256 "1753555dc581718bb62117bfe653e32125e833e29c444372773e1e0344cd6c18"

    livecheck do
      url "https://raw.githubusercontent.com/lambda-symbolics/autolith/refs/tags/v#{LATEST_VERSION}/qlfile"
      regex(/^git cl-exec-sandbox \S+ :ref (\h{40})$/i)
      strategy :page_match
    end
  end

  resource "defingerprinter" do
    url "https://github.com/chakanysystems/defingerprinter/archive/20ff2c26a89ce18fad0dc8bb4fdfd97f3d98327d.tar.gz"
    version "20ff2c26a89ce18fad0dc8bb4fdfd97f3d98327d"
    sha256 "17f1834325496e787c495c9ac186319459dbbb55b0bf474d1edacfa1b9257454"

    livecheck do
      url "https://raw.githubusercontent.com/lambda-symbolics/autolith/refs/tags/v#{LATEST_VERSION}/qlfile"
      regex(/^git defingerprinter \S+ :ref (\h{40})$/i)
      strategy :page_match
    end
  end

  resource "model-config" do
    url "https://huggingface.co/NationalDesignStudio/rampart/resolve/b1993e4e68b082835b80ffc65acc03325ea2e501/config.json"
    sha256 "003b84bbcd489f5e782fe5cad8f3249c3653ec880089abb1ccc398a0d895e3e6"
  end

  resource "model-tokenizer" do
    url "https://huggingface.co/NationalDesignStudio/rampart/resolve/b1993e4e68b082835b80ffc65acc03325ea2e501/tokenizer.json"
    sha256 "98ade711428b42a1b5343c403a73344535e92de8e19359cdb567ef34da210259"
  end

  resource "model-tokenizer-config" do
    url "https://huggingface.co/NationalDesignStudio/rampart/resolve/b1993e4e68b082835b80ffc65acc03325ea2e501/tokenizer_config.json"
    sha256 "0088a6f8bcdd4014184fb068b83ebb12896a9db2bb269a71f73de83fef24bceb"
  end

  resource "model-weights" do
    url "https://huggingface.co/NationalDesignStudio/rampart/resolve/b1993e4e68b082835b80ffc65acc03325ea2e501/onnx/model_q4.onnx"
    sha256 "9f27d24949b0581701071ea5ef522d77ccd3f50c525cc91eac4d265b0fc2afe5"
  end

  # Qlot materializes qlfile.lock's public Lisp sources, and Cargo fetches locked native-library sources.
  allow_network_access! :build

  def install
    # Resources mirror upstream's lockfiles; fail a bump that leaves one behind instead of mixing sources.
    if build.stable?
      lock = (buildpath/"qlfile.lock").read
      pins = %w[cl-exec-sandbox colorlisp defingerprinter].to_h do |name|
        [name, lock[/^\("#{Regexp.escape(name)}" \.\n.*\n.*:ref "(\h{40})"/, 1]]
      end
      pins["fff"] = (buildpath/"native/fff/commit").read.strip
      sbcl_version = (buildpath/"sbcl.version").read.strip
      pins["sbcl-source"] = "sbcl-#{sbcl_version}-source"
      pins.each do |name, pin|
        odie "resource \"#{name}\" must be pinned to #{pin.inspect}" if pin.nil? || resource(name).url.exclude?(pin)
      end
    end

    pkgshare.install buildpath.children
    runtime = libexec/"runtime"
    ENV.delete "SBCL_HOME"
    resource("sbcl-source").stage do
      # Introspection and recovery need sources matching the private runtime, not the host SBCL.
      # Keep contrib .asd build stubs outside the project's recursive ASDF registry.
      (libexec/"sbcl-source").mkpath
      cp_r Pathname.pwd.children, libexec/"sbcl-source"
      system "sh", "make.sh", "--with-sb-thread", "--prefix=#{runtime}",
                   "--xc-host=#{formula_opt_bin("sbcl")}/sbcl --no-userinit --no-sysinit"
      system "sh", "install.sh", "--prefix=#{runtime}"
    end
    ENV.prepend_path "PATH", runtime/"bin"
    ENV["AUTOLITH_SBCL"] = runtime/"bin/sbcl"
    ENV["AUTOLITH_SBCL_SOURCE_ROOT"] = libexec/"sbcl-source"
    library_paths = %w[libffi libyaml openssl@4].map { |dep| formula_opt_lib(dep) }.join(":")
    ENV[OS.mac? ? "DYLD_FALLBACK_LIBRARY_PATH" : "LD_LIBRARY_PATH"] = library_paths

    resource("cl-exec-sandbox").stage do
      system "bash", "scripts/build-helper"
      libexec.install "build/cl-exec-sandbox-process-group"
      libexec.install "build/cl-exec-sandbox-helper" if OS.linux?
    end
    ENV["CL_EXEC_SANDBOX_PROCESS_GROUP_HELPER"] = libexec/"cl-exec-sandbox-process-group"
    ENV["CL_EXEC_SANDBOX_HELPER"] = libexec/"cl-exec-sandbox-helper" if OS.linux?
    ENV["CL_EXEC_SANDBOX_BWRAP"] = formula_opt_bin("bubblewrap")/"bwrap" if OS.linux?

    resource("colorlisp").stage do
      includes = ["vendor/tree-sitter/include", "vendor/tree-sitter/src", *Dir["vendor/grammars/*/"]]
      sources = ["native/colorlisp-tree-sitter.c", "vendor/tree-sitter/src/lib.c",
                 *Dir.glob("vendor/grammars/**/parser.c", sort: false).sort,
                 *Dir.glob("vendor/grammars/**/scanner.c", sort: false).sort]
      library = shared_library("libcolorlisp-tree-sitter")
      system ENV.cc, (OS.mac? ? "-dynamiclib" : "-shared"), "-fPIC", "-O2", "-std=gnu11",
                    "-fvisibility=hidden", *includes.flat_map { |path| ["-I", path] }, "-o", library, *sources
      libexec.install library
    end
    ENV["COLORLISP_NATIVE_LIBRARY"] = libexec/shared_library("libcolorlisp-tree-sitter")

    resource("fff").stage do
      system "cargo", "build", "--release", "--locked", "--manifest-path", "crates/fff-c/Cargo.toml", "--lib"
      libexec.install "target/release/#{shared_library("libfff_c")}"
      # The library statically links these crates' C sources, whose licences require shipping their notices.
      lock = Pathname("Cargo.lock").read
      {
        "libgit2-sys"     => %w[libgit2/COPYING],
        "lmdb-master-sys" => %w[lmdb/libraries/liblmdb/LICENSE lmdb/libraries/liblmdb/COPYRIGHT],
      }.each do |crate, files|
        crate_version = lock[/^name = "#{crate}"\nversion = "([^"]+)"/, 1]
        source = Pathname(ENV.fetch("CARGO_HOME")).glob("registry/src/*/#{crate}-#{crate_version}").first
        odie "#{crate} #{crate_version} source not found" if source.nil?
        (pkgshare/"licenses"/crate).mkpath
        files.each { |file| cp source/file, pkgshare/"licenses"/crate }
      end
    end
    ENV["AUTOLITH_FFF_LIBRARY"] = libexec/shared_library("libfff_c")

    model = pkgshare/"rampart"
    %w[model-config model-tokenizer model-tokenizer-config].each do |name|
      resource(name).stage { model.install Pathname.pwd.children }
    end
    resource("model-weights").stage { (model/"onnx").install Pathname.pwd.children }
    resource("defingerprinter").stage do
      with_env(DEFINGERPRINTER_MODEL_DIR: model,
               DEFINGERPRINTER_RUNTIME:   formula_opt_lib("onnxruntime")/shared_library("libonnxruntime")) do
        system "cargo", "build", "--release", "--locked", "--lib"
      end
      libexec.install "target/release/#{shared_library("libdefingerprinter")}"
      (pkgshare/"defingerprinter").install "LICENSE", "ATTRIBUTION.md", "licenses"
    end
    ENV["AUTOLITH_DEFINGERPRINTER_LIBRARY"] = libexec/shared_library("libdefingerprinter")

    # Materialize Lisp releases in the keg instead of linking the disposable build HOME cache.
    ENV["QLOT_NO_CACHE"] = "1"
    resource("qlot").stage libexec/"qlot"
    # Qlot 1.8.4 ignores inherited ASDF configuration and searches its project tree first.
    bindings = libexec/"qlot/homebrew-cl+ssl"
    resource("cl+ssl").stage bindings
    config = bindings/"src/config.lisp"
    config.append_lines <<~LISP
      (cl+ssl/config:define-libssl-path "#{formula_opt_lib("openssl@4")}/#{shared_library("libssl")}")
      (cl+ssl/config:define-libcrypto-path "#{formula_opt_lib("openssl@4")}/#{shared_library("libcrypto")}")
    LISP
    # Keep the application's lock and Qlot's own TLS bootstrap on the same upstream binding.
    inreplace [pkgshare/"qlfile", pkgshare/"qlfile.lock"],
              "d7a92f9ed0cbae10f07b1b9a9c3c5cc179798748", "2f59226c91aa5667688d52dd60944a612ee688a1"
    # TODO: Remove once upstream locks this commit or a later one. The locked commit grants no licence;
    # this next one only adds COLL-Attribution, without code changes:
    # https://github.com/lambda-symbolics/autolith-asdf/commit/ad76c051cdae60f7286ed3f49a86b7c30713bfe1
    inreplace [pkgshare/"qlfile", pkgshare/"qlfile.lock"],
              "6e8d6bd90f65b1cd441018294858e1ad3134438d", "ad76c051cdae60f7286ed3f49a86b7c30713bfe1"
    system "sh", libexec/"qlot/scripts/setup.sh"
    qlot_setup = libexec/"qlot-homebrew-setup.lisp"
    qlot_setup.write <<~LISP
      (load "#{libexec}/qlot/.qlot/setup.lisp")
      (ql:quickload "cl+ssl/config" :silent t)
      (assert (equal (truename (asdf:system-source-file :cl+ssl)) (truename #P"#{bindings}/cl+ssl.asd")))
      (ql:quickload "cl+ssl" :silent t)
      (assert (= 4 (ldb (byte 4 28) (cl+ssl::openssl-version-num))))
    LISP
    with_env(QLOT_SETUP_FILE: qlot_setup) do
      cd pkgshare do
        system libexec/"qlot/bin/qlot", "install", "--jobs", "1"
      end
    end
    # Fail rather than bottle this library without its licence.
    if pkgshare.glob(".qlot/dists/autolith-asdf/software/*/LICENSE.lisp").empty?
      odie "autolith-asdf was installed without its licence"
    end
    installed_bindings = pkgshare.glob(".qlot/dists/cl+ssl/software/*").fetch(0)
    cp config, installed_bindings/"src/config.lisp"
    ENV["ASDF_OUTPUT_TRANSLATIONS"] =
      "(:output-translations (t \"#{pkgshare}/fasls/\") :ignore-inherited-configuration)"
    system runtime/"bin/sbcl", "--noinform", "--no-userinit", "--no-sysinit", "--non-interactive",
           "--load", pkgshare/".qlot/setup.lisp", "--eval", "(require :asdf)",
           "--eval", "(asdf:load-asd #P\"#{pkgshare}/autolith.asd\")",
           "--load", pkgshare/"script/roots.lisp",
           "--eval", "(asdf:load-system :autolith)",
           "--eval", "(autolith-script-preload-repository-lodes #P\"#{pkgshare}/\")",
           "--eval", "(handler-bind ((warning #'error)) " \
                     "(dolist (entry '((\"cl-skills\" \"src/package.lisp\") " \
                     "(\"image-daemon\" \"src/package.lisp\") (\"sbcl-workers\" \"source/package.lisp\"))) " \
                     "(load (apply #'asdf:system-relative-pathname entry) :verbose nil :print nil)))"

    # Cores are machine-local state: construct and probe them, but never bottle a build-host image.
    images = buildpath/"images"
    system runtime/"bin/sbcl", "--script", pkgshare/"script/build-recovery.lisp",
           images/"recovery/autolith-recovery.core"
    system runtime/"bin/sbcl", "--script", pkgshare/"script/build-active.lisp", images/"active/autolith-active.core"

    (libexec/"materialize-images.pl").write <<~PERL
      use strict;
      use warnings;
      use Fcntl qw(LOCK_EX);
      use File::Path qw(make_path);
      my ($directory, $source, $sbcl) = @ARGV;
      make_path($directory);
      open my $lock, '>>', "$directory/.lock" or die "image lock: $!";
      flock($lock, LOCK_EX) or die "image lock: $!";
      open STDOUT, '>&', STDERR or die "redirect image output: $!";
      for my $kind ('recovery', 'active') {
        my $core = "$directory/$kind/autolith-$kind.core";
        my $probe = $kind eq 'recovery' ? '--probe' : '--autolith-internal-active-image-probe';
        if (-f $core && -f "$directory/$kind/manifest.sexp") {
          next if system($sbcl, '--noinform', '--core', $core, '--end-runtime-options', "$source/", $probe) == 0;
        }
        system($sbcl, '--script', "$source/script/build-$kind.lisp", $core) == 0
          or die "could not construct $kind image";
      }
    PERL
    library_path_env = OS.mac? ? "DYLD_FALLBACK_LIBRARY_PATH" : "LD_LIBRARY_PATH"
    linux_helpers = if OS.linux?
      <<~ENV_SH.chomp
        export CL_EXEC_SANDBOX_HELPER="#{libexec}/cl-exec-sandbox-helper"
        export CL_EXEC_SANDBOX_BWRAP="#{formula_opt_bin("bubblewrap")}/bwrap"
      ENV_SH
    end
    (bin/"autolith").write <<~SH
      #!/bin/bash
      set -e
      export QLOT_NO_CACHE=1
      export AUTOLITH_SBCL="#{runtime}/bin/sbcl"
      export SBCL_HOME="#{runtime}/lib/sbcl"
      export AUTOLITH_SBCL_SOURCE_ROOT="#{libexec}/sbcl-source"
      export COLORLISP_NATIVE_LIBRARY="#{libexec}/#{shared_library("libcolorlisp-tree-sitter")}"
      export AUTOLITH_FFF_LIBRARY="#{libexec}/#{shared_library("libfff_c")}"
      export AUTOLITH_DEFINGERPRINTER_LIBRARY="#{libexec}/#{shared_library("libdefingerprinter")}"
      export CL_EXEC_SANDBOX_PROCESS_GROUP_HELPER="#{libexec}/cl-exec-sandbox-process-group"
      #{linux_helpers}
      export #{library_path_env}="#{library_paths}"
      state="${XDG_DATA_HOME:-$HOME/.local/share}/autolith/homebrew/#{pkg_version}"
      mkdir -p "$state/fasls"
      export ASDF_OUTPUT_TRANSLATIONS="(:output-translations (t \\"$state/fasls/\\") :ignore-inherited-configuration)"
      "#{formula_opt_bin("perl")}/perl" "#{libexec}/materialize-images.pl" "$state/images" "#{pkgshare}" "$AUTOLITH_SBCL"
      export AUTOLITH_ACTIVE_CORE="$state/images/active/autolith-active.core"
      export AUTOLITH_RECOVERY_CORE="$state/images/recovery/autolith-recovery.core"
      exec "#{formula_opt_bin("bash")}/bash" "#{pkgshare}/bin/autolith" "$@"
    SH
    chmod 0755, bin/"autolith"
  end

  service do
    run [opt_bin/"autolith", "acp", "--http", "127.0.0.1:8737"]
    log_path var/"log/autolith.log"
    error_log_path var/"log/autolith.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/autolith --version")
    output = shell_output("#{bin}/autolith --pristine models")
    assert_match(/gpt-|claude-|gemini-/, output)
    image_root = testpath/".local/share/autolith/homebrew"/pkg_version.to_s/"images"
    assert_path_exists image_root/"active/manifest.sexp"
    assert_path_exists image_root/"recovery/manifest.sexp"

    system formula_opt_bin("openssl@4")/"openssl", "req", "-x509", "-newkey", "ec",
           "-pkeyopt", "ec_paramgen_curve:P-256", "-noenc", "-keyout", File::NULL,
           "-outform", "DER", "-out", "cert.der", "-subj", "/CN=example.test"
    (testpath/"crypto.lisp").write <<~LISP
      (load "#{pkgshare}/.qlot/setup.lisp")
      (ql:quickload :cl+ssl :silent t)
      (dolist (library '((cl+ssl::libssl . "#{formula_opt_lib("openssl@4")}/#{shared_library("libssl")}")
                         (cl+ssl::libcrypto . "#{formula_opt_lib("openssl@4")}/#{shared_library("libcrypto")}")))
        (assert (equal (truename (cffi:foreign-library-pathname (car library))) (truename (cdr library)))))
      (assert (= 4 (ldb (byte 4 28) (cl+ssl::openssl-version-num))))
      (cl+ssl:ssl-ctx-free (cl+ssl:make-context))
      (let ((cert (cl+ssl:decode-certificate-from-file #P"cert.der")))
        (unwind-protect (assert (cl+ssl:verify-hostname cert "example.test"))
          (cl+ssl:x509-free cert)))
    LISP
    system libexec/"runtime/bin/sbcl", "--script", "crypto.lisp"
  end
end
