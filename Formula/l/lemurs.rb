class Lemurs < Formula
  desc "Customizable TUI display and login manager"
  homepage "https://github.com/coastalwhite/lemurs"
  url "https://github.com/coastalwhite/lemurs/archive/refs/tags/v0.4.0.tar.gz"
  sha256 "05641ea9f0b8fa459c737adccd2f4714fd29e69e07a213c117b35013837bfe3a"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/coastalwhite/lemurs.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "77fcdee41ef37af75669f0eb2f258afe4abdbfce12f29d6ebc92a04ba0811bfd"
    sha256 cellar: :any, arm64_linux:  "29ccfed7e2a747ea39199398c158c0a4611fbe87b262d6fcd521331804b88984"
    sha256 cellar: :any, x86_64_linux: "976b90d912ac618ec10bac0bfd87bae99a18ab2d347a73dff53f660344c560a4"
  end

  depends_on "rust" => :build
  depends_on :linux
  depends_on "linux-pam"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    inreplace "extra/lemurs.service", "/usr/bin/lemurs", opt_bin/"lemurs"
    pkgshare.install Dir["extra/*"]
  end

  def caveats
    <<~EOS
      Lemurs must run as root on its own TTY. Sample configuration, PAM and
      systemd files are in:
        #{opt_pkgshare}

      Copy them to the locations Lemurs reads before enabling the service:
        config.toml, xsetup.sh  /etc/lemurs/
        lemurs.pam              /etc/pam.d/lemurs
        lemurs.service          /etc/systemd/system/

      Lemurs uses Homebrew's linux-pam, which loads modules named without a
      path only from:
        #{formula_opt_lib("linux-pam")}/security

      On systemd hosts, add this line to /etc/pam.d/lemurs, using the path of
      your distribution's module, or logins get no logind session:
        session optional /absolute/path/pam_systemd.so

      The sample file includes /etc/pam.d/login. If that stack uses other
      modules that only your distribution provides, such as pam_selinux.so,
      replace the include with rules that give their absolute paths.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lemurs --version")

    (testpath/"wayland").mkpath
    (testpath/"wayland/homebrew-session").write "#!/bin/sh\n"
    (testpath/"wayland/homebrew-session").chmod 0755
    (testpath/"cache").write "homebrew-session\nbrewtest\n"
    (testpath/"config.toml").write <<~TOML
      cache_path = "#{testpath}/cache"

      [wayland]
      scripts_path = "#{testpath}/wayland"
    TOML

    assert_match(/^homebrew-session$/, shell_output("#{bin}/lemurs envs --config config.toml"))
    output = shell_output("#{bin}/lemurs cache --config config.toml")
    assert_match "environment: 'homebrew-session'", output
    assert_match "username: 'brewtest'", output
  end
end
