class Donacord < Formula
  include Language::Python::Virtualenv

  desc "Feature-rich Discord client for the terminal"
  homepage "https://github.com/donacord/donacord"
  url "https://github.com/donacord/donacord/archive/refs/tags/1.6.2.tar.gz"
  sha256 "1e830070ec805ee97ac87c5681f2789bc4fd191021ff04e877861b9962594b53"
  # Donacord License: https://github.com/donacord/donacord/blob/1.6.2/LICENSE
  # It allows redistributing binaries only when they are built from unmodified source and include the license.
  # Do not patch Donacord itself in this formula.
  license :cannot_represent

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "023946b5cce1fbd808894d3734e03d80de79209089671568183c36e8c2962e4b"
    sha256 cellar: :any, arm64_tahoe:   "0e3d637475005c68b94c31de737242ab9f16633e2d072593c8411b2b9da05216"
    sha256 cellar: :any, arm64_sequoia: "2df6362c8468e666e6e965b244276905597d40567cd532c19756af6539109b27"
    sha256 cellar: :any, arm64_linux:   "064264b7d32c648054c599384be5f05754d2272a50747eb536fc82cd82f44178"
    sha256 cellar: :any, x86_64_linux:  "6d668ef1b7acb412f6e182b83abc1b1cf77f1982025f4552db28d11287377997"
  end

  depends_on "cython" => :build
  depends_on "maturin" => :build
  depends_on "python-setuptools" => :build
  depends_on "rust" => :build
  depends_on "certifi" => :no_linkage
  depends_on "cffi" => :no_linkage
  depends_on "libsndfile"
  depends_on "numpy" => :no_linkage
  depends_on "pycparser" => :no_linkage
  depends_on "python@3.15"

  on_linux do
    depends_on "pulseaudio"
  end

  pypi_packages package_name:     "",
                exclude_packages: %w[certifi cffi numpy pycparser setuptools],
                extra_packages:   %w[
                  flit-core orjson psutil pycryptodome python-socks soundcard soundfile websocket-client
                ]

  resource "flit-core" do
    url "https://files.pythonhosted.org/packages/69/59/b6fc2188dfc7ea4f936cd12b49d707f66a1cb7a1d2c16172963534db741b/flit_core-3.12.0.tar.gz"
    sha256 "18f63100d6f94385c6ed57a72073443e1a71a4acb4339491615d0f16d6ff01b2"
  end

  resource "orjson" do
    url "https://files.pythonhosted.org/packages/f2/72/380b97dc45bd162d23afe5194721ef678d9eac7cfaa549fe2873f7f0a518/orjson-3.13.0.tar.gz"
    sha256 "d1de5eb04485110c5da4c657e49168995d55e076b1ce60f1a042e254f4186c4f"
  end

  resource "psutil" do
    url "https://files.pythonhosted.org/packages/aa/c6/d1ddf4abb55e93cebc4f2ed8b5d6dbad109ecb8d63748dd2b20ab5e57ebe/psutil-7.2.2.tar.gz"
    sha256 "0746f5f8d406af344fd547f1c8daa5f5c33dbc293bb8d6a16d80b4bb88f59372"
  end

  resource "pycryptodome" do
    url "https://files.pythonhosted.org/packages/76/a3/89358ba8afd9d20f9cda7043c5ef26bbb69a563a5b068a9df9e51c2dc0de/pycryptodome-4.8.0.tar.gz"
    sha256 "5b3f2e89b0c2850ece98c8df35aac1b7b5fece17a48bf09b2cab04c64662c562"
  end

  resource "python-socks" do
    url "https://files.pythonhosted.org/packages/95/c6/4036f0b1bbcbd2bb863dbc82bc1b48c304553f070cc067cdeb797268af6c/python_socks-3.2.2.tar.gz"
    sha256 "307cca18f0b464cdc48341578e521832c4878690a6f87b82dfad7bad7474b78f"
  end

  resource "soundcard" do
    url "https://files.pythonhosted.org/packages/f5/ef/85322a77399b19b23bd741ad57d86677687cdf9c9d9bc01997bc6bf9d30d/soundcard-0.4.6.tar.gz"
    sha256 "9b46d64a26f97cd7d88bcfc385c97c069f97c5ec3404e4e7c23771598a8cf47b"
  end

  resource "soundfile" do
    url "https://files.pythonhosted.org/packages/d2/db/949331952a6fb1c5b12e9de80fd08747966c2039d1a61db4764fbd3981c2/soundfile-0.14.0.tar.gz"
    sha256 "ba1c1a2d618bca5c406647c83b89f07cc8810fa506a50622a6993ba130c1de11"
  end

  resource "typing-extensions" do
    url "https://files.pythonhosted.org/packages/f6/cc/6253133b5bb138fc3306cebfbda2c520f545d36b5be2c7255cc528bb45d6/typing_extensions-4.16.0.tar.gz"
    sha256 "dc983d19a509c94dba722ee6abd33940f7c05a89e243c47e907eb4db6f1a43e5"
  end

  resource "websocket-client" do
    url "https://files.pythonhosted.org/packages/d8/cb/a5abcc2891249f393827c650c6296660ce40374ac22d99ab9aea41f9d2a2/websocket_client-1.9.2.tar.gz"
    sha256 "0fcb57545848be86992e128218fd96dd87a6769ffdb1a968dff79632b85604d0"
  end

  deny_network_access!

  def fetch
    resource("orjson").stage { system "cargo", "fetch", "--locked" }
  end

  def install
    ENV.append_path "PYTHONPATH", formula_opt_libexec("cython")/Language::Python.site_packages("python3.15")
    ENV.append_path "PYTHONPATH", formula_opt_prefix("maturin")/Language::Python.site_packages("python3.15")
    ENV["CARGO_NET_OFFLINE"] = "true"

    venv = virtualenv_create(libexec, "python3.15")
    venv.pip_install resource("flit-core"), build_isolation: false
    patched = %w[soundcard soundfile]
    venv.pip_install resources.reject { |r| ["flit-core", *patched].include?(r.name) }, build_isolation: false

    # These third-party libraries search for the system's audio libraries, so point them at Homebrew's.
    resource("soundfile").stage do
      libsndfile = formula_opt_lib("libsndfile")/shared_library("libsndfile")
      inreplace "soundfile.py", "_find_library('sndfile')", "'#{libsndfile}'"
      venv.pip_install Pathname.pwd, build_isolation: false
    end
    resource("soundcard").stage do
      if OS.linux?
        inreplace "soundcard/pulseaudio.py" do |s|
          s.gsub! "_ffi.dlopen('pulse')", "_ffi.dlopen('#{formula_opt_lib("pulseaudio")}/libpulse.so')"
          # Donacord's own build applies this change, so that it can run without a sound server.
          s.gsub! "assert self._pa_context_get_state(self.context)==_pa.PA_CONTEXT_READY",
                  "if self._pa_context_get_state(self.context) != _pa.PA_CONTEXT_READY: " \
                  "raise RuntimeError('PulseAudio context not ready')"
        end
      end
      venv.pip_install Pathname.pwd, build_isolation: false
    end

    system libexec/"bin/python", "setup.py", "build_ext", "--inplace"
    (libexec/"app").install "main.py", "donacord", "donacord_cython"
    pkgshare.install "themes"
    doc.install Dir["docs/*"]
    prefix.install "LICENSE"
    (bin/"donacord").write <<~SH
      #!/bin/bash
      exec "#{opt_libexec}/bin/python" "#{opt_libexec}/app/main.py" "$@"
    SH
  end

  def caveats
    <<~EOS
      Donacord is source-available, not open source. Its license does not allow
      publishing modified versions: #{opt_prefix}/LICENSE

      Discord does not allow third-party clients and may ban accounts that use them.

      This is the "lite" version, without voice calls and the terminal media player.
    EOS
  end

  test do
    require "pty"
    require "timeout"

    # Donacord creates its runtime directory at startup, by default in /run/user on Linux.
    ENV["XDG_RUNTIME_DIR"] = testpath/"run"

    assert_match version.to_s, shell_output("#{bin}/donacord --version")

    cd libexec/"app" do
      system libexec/"bin/python", "-c", "import donacord_cython.search, donacord_cython.tui, orjson, soundfile"
    end

    output = +""
    r, w, pid = PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
                          "stty rows 50 cols 140; exec #{bin}/donacord --config #{testpath}/config.ini --colors")
    begin
      Timeout.timeout(60) do
        output << r.readpartial(4096) until output.include?("toggle")
      end
    rescue EOFError, Errno::EIO, Timeout::Error
      nil
    ensure
      Process.kill "KILL", pid
      r.close
      w.close
      Process.wait pid
    end
    assert_match "toggle", output
    assert_match "theme", (testpath/"config.ini").read
  end
end
