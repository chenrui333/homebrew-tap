class T3code < Formula
  desc "Standalone T3 coding-agent server and browser interface"
  homepage "https://t3.codes"
  url "https://github.com/pingdotgg/t3code/archive/refs/tags/v0.1.18.tar.gz"
  sha256 "45d356f07dbad7db6ab1e25adcba296fa3895f819643e7ef7a8f619396209a90"
  license "MIT"
  head "https://github.com/pingdotgg/t3code.git", branch: "main"

  # Upstream also tags preview builds such as `mobile-ios-preview-build/<commit>`.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "fb93af1b70bf87dd1fc6ad6eec28cf8021c4e980cd3b6ea4fedbae18d117559f"
    sha256 cellar: :any, arm64_tahoe:   "6e4c05ae993f6ef082b53719a6dfa4c2a14c3ed5838c3497e60a3d47235c62bc"
    sha256 cellar: :any, arm64_sequoia: "6f6579e0e16fc6285071847953398962851d6c8f42c1224ce3654498f71f580d"
    sha256 cellar: :any, arm64_linux:   "175626da090cc1cac762728d4dbef5ca54b08dcf98a1ccfe2e9ad1382af8f017"
    sha256 cellar: :any, x86_64_linux:  "c0f9002afe29f5b920b7f5b1755dc0acd1a1b34a4ee406ecec277e709bef50ea"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "pnpm" => :build
  depends_on "python@3.14" => :build
  depends_on "rust" => :build
  depends_on "node"
  depends_on "onnxruntime"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # `install` checks that each of these is the version in upstream's pnpm-lock.yaml.
  resource "fff" do
    url "https://github.com/dmtrKovalenko/fff/archive/refs/tags/v0.11.0.tar.gz"
    sha256 "6451acd63168af029e3afc28faf534a9389b941d01467027a0e5e7bac180b26d"

    livecheck do
      url "https://raw.githubusercontent.com/pingdotgg/t3code/refs/tags/v#{LATEST_VERSION}/pnpm-lock.yaml"
      regex(%r{^\s+['"]?@ff-labs/fff-node@v?(\d+(?:\.\d+)+)}i)
      strategy :page_match
    end
  end

  # Not every version has a tag; npm names the commit (`npm view ffi-rs@<version> gitHead`).
  resource "ffi-rs" do
    url "https://github.com/zhangyuang/node-ffi-rs/archive/d93e1748d68f5f688e9d57cb8efa8e4007ac29f4.tar.gz"
    version "1.3.7"
    sha256 "5015ad7c332562ca98ae1a99d816a3428f44e9a26982ed038c6efd5405936e2e"

    livecheck do
      skip "Must match pnpm-lock.yaml"
    end
  end

  resource "onnxruntime-node" do
    url "https://github.com/microsoft/onnxruntime.git",
        tag:       "v1.31.1",
        revision:  "6af1a932e2286d5c58166085d24c68783033edee",
        only_path: "js/node"

    livecheck do
      skip "Must match pnpm-lock.yaml"
    end
  end

  resource "transcribe-cpp" do
    url "https://github.com/handy-computer/transcribe.cpp/archive/refs/tags/v0.6.0.tar.gz"
    sha256 "ae169b69f2406878d61401c2779f7ba33e7de9328b6703362add4aabfcb28253"

    livecheck do
      url "https://raw.githubusercontent.com/pingdotgg/t3code/refs/tags/v#{LATEST_VERSION}/pnpm-lock.yaml"
      regex(/^\s+['"]?transcribe-cpp@v?(\d+(?:\.\d+)+)/i)
      strategy :page_match
    end
  end

  # Build tools acquire source dependencies; the test serves a loopback fixture.
  allow_network_access! [:build, :test]

  def install
    lock = (buildpath/"pnpm-lock.yaml").read
    { "fff" => "@ff-labs/fff-node", "ffi-rs" => "ffi-rs", "onnxruntime-node" => "onnxruntime-node",
      "transcribe-cpp" => "transcribe-cpp" }.each do |name, package|
      locked = lock.scan(/^  '?#{Regexp.escape(package)}@(\d+(?:\.\d+)+)/).flatten.uniq
      built = resource(name).version.to_s
      odie "Resource #{name} is #{built}, but pnpm-lock.yaml has #{locked.join(", ")}" if locked != [built]
    end

    ENV["npm_config_build_from_source"] = "true"
    ENV["npm_config_nodedir"] = formula_opt_prefix("node")
    ENV["PYTHON"] = formula_opt_bin("python@3.14")/"python3.14"
    ENV["ELECTRON_SKIP_BINARY_DOWNLOAD"] = "1"
    ENV["PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD"] = "1"
    system "pnpm", "install", "--frozen-lockfile", "--ignore-scripts"
    package = JSON.parse((buildpath/"apps/server/package.json").read)
    package["version"] = version.to_s
    (buildpath/"apps/server/package.json").atomic_write(JSON.generate(package))
    platform_os = OS.mac? ? "darwin" : "linux"
    platform_arch = Hardware::CPU.arm? ? "arm64" : "x64"
    platform = "#{platform_os}-#{platform_arch}"
    native_platform = OS.mac? ? platform : "#{platform}-gnu"
    cd (buildpath/"apps/server/node_modules/node-pty").realpath do
      system "node", formula_opt_libexec("node")/"lib/node_modules/npm/node_modules/node-gyp/bin/node-gyp.js",
             "rebuild"
      rm_r "prebuilds" if Pathname("prebuilds").exist?
      rm_r "third_party" # Windows only
    end
    resource("ffi-rs").stage do
      system "cargo", "build", "--lib", "--release", "--locked"
      native = OS.mac? ? "target/release/libffi_rs.dylib" : "target/release/libffi_rs.so"
      package_dir = buildpath.glob("node_modules/.pnpm/@yuuang+ffi-rs-#{native_platform}@*").fetch(0)
      target = package_dir/"node_modules/@yuuang/ffi-rs-#{native_platform}"
      cp native, target/"ffi-rs.#{native_platform}.node"
    end
    resource("fff").stage do
      system "cargo", "build", "--lib", "--release", "--locked", "--manifest-path", "crates/fff-c/Cargo.toml"
      name = OS.mac? ? "libfff_c.dylib" : "libfff_c.so"
      package_dir = buildpath.glob("node_modules/.pnpm/@ff-labs+fff-bin-#{native_platform}@*").fetch(0)
      target = package_dir/"node_modules/@ff-labs/fff-bin-#{native_platform}"
      cp "target/release/#{name}", target/name
    end
    # The npm package contains koffi's source and headers.
    cd (buildpath/"apps/server/node_modules/koffi").realpath do
      args = OS.mac? ? ["-d", "NODE_JS_LINK_FLAGS=-Wl,-undefined,dynamic_lookup"] : []
      system "node", "cnoke.cjs", "-P", ".", "-D", "src/koffi", "--release", *args
      target = Pathname("../@koromix/koffi-#{platform}/#{platform.tr("-", "_")}/koffi.node")
      rm target
      mv "build/koffi/#{platform.tr("-", "_")}/koffi.node", target
      rm_r target.dirname.dirname/"musl_#{platform_arch}" if OS.linux?
      rm_r "build"
    end
    # Build the Node.js binding against Homebrew's onnxruntime; the npm package has both for every platform.
    onnxruntime_node = (buildpath/"apps/server/node_modules/onnxruntime-node").realpath
    rm_r onnxruntime_node/"bin"
    binding = onnxruntime_node/"bin/napi-v6/#{platform_os}/#{platform_arch}/onnxruntime_binding.node"
    binding.dirname.mkpath
    resource("onnxruntime-node").stage do
      headers = buildpath.glob("node_modules/.pnpm/node-addon-api@*/node_modules/node-addon-api").fetch(0)
      linker_flags = OS.mac? ? %w[-bundle -undefined dynamic_lookup] : %w[-shared -fPIC]
      system ENV.cxx, "-std=c++20", *linker_flags, "-DNAPI_VERSION=6", "-DORT_API_MANUAL_INIT",
             "-I#{formula_opt_include("node")}/node", "-I#{headers}",
             "-I#{formula_opt_include("onnxruntime")}/onnxruntime", *Dir["**/node/src/*.cc"],
             "-L#{formula_opt_lib("onnxruntime")}", "-lonnxruntime", "-o", binding
    end
    resource("transcribe-cpp").stage do
      origin = OS.mac? ? loader_path : "$ORIGIN"
      args = %W[
        -DCMAKE_INSTALL_RPATH=#{origin}
        -DCMAKE_PLATFORM_NO_VERSIONED_SONAME=ON
        -DGGML_CCACHE=OFF
        -DGGML_NATIVE=OFF
        -DTRANSCRIBE_BUILD_EXAMPLES=OFF
        -DTRANSCRIBE_BUILD_SHARED=ON
        -DTRANSCRIBE_BUILD_TESTS=OFF
      ]
      args << if OS.mac?
        "-DGGML_METAL_EMBED_LIBRARY=ON"
      else
        "-DTRANSCRIBE_GGML_BACKEND_DL=ON"
      end
      # As in upstream's package: choose the code for the user's CPU at run time.
      # Not on ARM, whose variants need `-march`, which Homebrew's compiler wrapper removes.
      args << "-DGGML_CPU_ALL_VARIANTS=ON" if OS.linux? && Hardware::CPU.intel?
      system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args(install_prefix: buildpath/"transcribe")
      system "cmake", "--build", "build"
      system "cmake", "--install", "build"

      # Keep contract.json, which says which JavaScript version the libraries belong to.
      backend = OS.mac? ? "metal" : "cpu-vulkan"
      target = buildpath.glob("node_modules/.pnpm/@transcribe-cpp+#{platform}-#{backend}@*" \
                              "/node_modules/@transcribe-cpp/#{platform}-#{backend}").fetch(0)
      rm target.glob("*.{dylib,so}")
      inreplace target/"contract.json", /"vulkan",\s*/, "" if OS.linux?
      cp (buildpath/"transcribe/lib").glob("lib*.{dylib,so}"), target
    end
    system "cargo", "install", *std_cargo_args(path: "native/resource-monitor", root: libexec/"native")
    system "pnpm", "--filter", "@t3tools/web", "run", "build"
    cd "apps/server" do
      system "pnpm", "exec", "node", "scripts/cli.ts", "build"
    end
    # Match upstream's standalone archive boundary instead of shipping development/native compiler trees.
    (libexec/"apps/server").install "apps/server/dist"
    (libexec/"apps/web").install "apps/web/dist"
    server_dir = (buildpath/"apps/server").to_s
    system "node", "--input-type=module", "--eval", <<~JS
      import { cpSync, existsSync, mkdirSync, readFileSync, realpathSync, rmSync } from 'node:fs';
      import { createRequire } from 'node:module';
      import { dirname, join, sep } from 'node:path';
      import { selectCliRuntimeExternalDependencies } from './scripts/lib/cli-external-packages.ts';
      const manifest = directory => JSON.parse(readFileSync(join(directory, 'package.json'), 'utf8'));
      const locate = (directory, name) => {
        for (const root of createRequire(join(directory, 'package.json')).resolve.paths(name) ?? []) {
          const candidate = join(root, name);
          if (existsSync(join(candidate, 'package.json'))) return realpathSync(candidate);
        }
      };
      const server = #{server_dir.to_json};
      const runtime = #{libexec.to_s.to_json};
      const queue = [[server, runtime]];
      const visited = new Set();
      while (queue.length) {
        const [source, destination] = queue.shift();
        const key = source + '\\0' + destination;
        if (visited.has(key)) continue;
        visited.add(key);
        const pkg = manifest(source);
        const dependencies = source === server
          ? selectCliRuntimeExternalDependencies(pkg.dependencies)
          : { ...pkg.dependencies, ...pkg.optionalDependencies };
        for (const name of Object.keys(dependencies).sort()) {
          // This optional provider's proprietary executables are configured separately, never repackaged.
          if (name.startsWith('@cursor/sdk-')) continue;
          const optional = name in (pkg.optionalDependencies ?? {});
          const dependency = locate(source, name);
          if (!dependency) {
            if (optional) continue;
            throw new Error(`Missing installed runtime dependency ${name} from ${source}`);
          }
          const required = manifest(dependency);
          if (optional && ['os', 'cpu', 'libc'].some(field => {
            const value = field === 'os' ? process.platform : field === 'cpu' ? process.arch : 'glibc';
            const choices = required[field] ?? [];
            return choices.includes('!' + value) ||
              (choices.some(choice => !choice.startsWith('!')) && !choices.includes(value));
          })) continue;
          let target = locate(destination, name);
          if (!target || manifest(target).version !== required.version) {
            const hoisted = join(runtime, 'node_modules', name);
            target = existsSync(join(hoisted, 'package.json')) ? join(destination, 'node_modules', name) : hoisted;
            rmSync(target, { recursive: true, force: true });
            mkdirSync(dirname(target), { recursive: true });
            const nested = join(dependency, 'node_modules');
            cpSync(dependency, target, {
              recursive: true, dereference: true,
              filter: path => path !== nested && !path.startsWith(nested + sep),
            });
          }
          queue.push([dependency, target]);
        }
      }
    JS
    (bin/"t3").write <<~SH
      #!/bin/bash
      export T3CODE_RESOURCE_MONITOR_PATH="#{opt_libexec}/native/bin/t3-resource-monitor"
      exec "#{formula_opt_bin("node")}/node" "#{libexec}/apps/server/dist/bin.mjs" "$@"
    SH
    chmod 0755, bin/"t3"
  end

  def caveats
    <<~EOS
      This is the standalone t3 server and browser UI, not the Electron desktop app.
      Configure agent-provider CLIs and credentials separately. The optional Cursor
      SDK provider's proprietary native executables are not bundled in this source formula.
      The native parts for the terminal, file search, speech recognition and resource
      monitoring are built from source. Speech recognition uses only the CPU on Linux.
    EOS
  end

  service do
    run [opt_bin/"t3"]
    environment_variables T3CODE_HOST: "127.0.0.1", T3CODE_NO_BROWSER: "true"
    log_path var/"log/t3code.log"
    error_log_path var/"log/t3code.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/t3 --version")
    ENV["T3CODE_HOME"] = (testpath/"data").to_s
    ENV["T3CODE_HOST"] = "127.0.0.1"
    ENV["T3CODE_NO_BROWSER"] = "true"
    ENV["T3CODE_PORT"] = free_port.to_s
    pid = spawn bin/"t3", out: (testpath/"server.log").to_s, err: (testpath/"server.log").to_s
    begin
      sleep 1
      html = shell_output("curl --silent --show-error --retry 30 --retry-connrefused --retry-delay 1 " \
                          "http://127.0.0.1:#{ENV.fetch("T3CODE_PORT")}/")
      assert_match "<html", html
      assert_match "assets/", html
    ensure
      Process.kill "TERM", pid
      Process.wait pid
    end

    # Load each native part; the model has a single step that returns its input.
    (testpath/"native.mjs").write <<~JS
      import assert from "node:assert";
      import { createRequire } from "node:module";
      const root = "#{libexec}/node_modules/";
      const require = createRequire(root);
      assert.equal(typeof require("ffi-rs").load, "function");
      const { InferenceSession, Tensor } = require("onnxruntime-node");
      const model = "CAg6NwoQCgF4EgF5IghJZGVudGl0eRIBZ1oPCgF4EgoKCAgBEgQKAggBYg8KAXkSCgoICAESBAoCCAFCAhAN"; // spellchecker:disable-line
      const session = await InferenceSession.create(Buffer.from(model, "base64"), { executionProviders: ["cpu"] });
      assert.equal((await session.run({ x: new Tensor("float32", [42], [1]) })).y.data[0], 42);
      const { FileFinder } = await import(root + "@ff-labs/fff-node/dist/index.js");
      assert(FileFinder.healthCheckStatic().ok);
      // Loads its library through koffi.
      const speech = await import(root + "transcribe-cpp/dist/index.js");
      assert(speech.getAvailableBackends().some(backend => backend.kind === "cpu"));
      require("node-pty").spawn("/bin/echo", ["terminal works"], {}).onData(text => process.stdout.write(text));
    JS
    assert_match "terminal works", shell_output("#{formula_opt_bin("node")}/node native.mjs")
    assert_empty libexec.glob("node_modules/**/{*.dll,*.exe,musl_*,*-musl}")
  end
end
