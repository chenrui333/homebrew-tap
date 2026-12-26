class Otti < Formula
  desc "One-time password manager with a terminal interface"
  homepage "https://forge.dnaka91.rocks/dnaka91/otti"
  url "https://forge.dnaka91.rocks/dnaka91/otti.git",
      tag:      "v0.2.7",
      revision: "254a6cc5ce907f83529d488467e1f0fe6080738c"
  license "AGPL-3.0-only"
  head "https://forge.dnaka91.rocks/dnaka91/otti.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "9205589a9450227b098ddc062cfd2f2b3972bb5e2b9662200cfeda79f8aa848a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6f54598afca6bb5279b995f210b6af7846cab5db752a836ff6b731daf33300d5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f4f1dd02e4e9546a081e78011c7a7c7341f90fd9f629bd7d12a13b0e33c691a9"
    sha256 cellar: :any,                 arm64_linux:   "479d7d0f2f57d970ecb5a50fcd493665df3d1e3be4d4d0af77a52f85992575e3"
    sha256 cellar: :any,                 x86_64_linux:  "b804c2ae1ef982e696a8ce7a7fd8eb6918d514d9e29ac3cf35a15f6f520e1b74"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    # Encrypted Aegis and andOTP backups are read with aes-gcm, which is affected by CVE-2023-42811.
    # TODO: Remove when a release newer than 0.2.7 locks aes-gcm 0.10.3 or later.
    system "cargo", "update", "--package", "aes-gcm", "--precise", "0.10.3" unless build.head?
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Codes are always generated with SHA-1, which is wrong for accounts that use SHA-256 or SHA-512.
    # TODO: Remove when https://forge.dnaka91.rocks/dnaka91/otti/src/branch/main/src/main.rs uses acc.algorithm.
    sha1_call = /otti_gen::generate::<otti_gen::Sha1>\(\s*&acc\.secret,\s*&acc\.otp,\s*Some\(acc\.digits\),?\s*\)/
    odie "Expected three generate calls" if File.read("src/main.rs").scan(sha1_call).length != 3
    inreplace "src/main.rs", sha1_call, "generate_code(acc)"
    File.open("src/main.rs", "a") do |f|
      f.write <<~RUST

        fn generate_code(acc: &otti_core::Account) -> Result<otti_gen::OtpCode, otti_gen::Error> {
            use otti_core::Algorithm;
            let digits = Some(acc.digits);
            match acc.algorithm {
                Algorithm::Sha1 => otti_gen::generate::<otti_gen::Sha1>(&acc.secret, &acc.otp, digits),
                Algorithm::Sha256 => otti_gen::generate::<otti_gen::Sha256>(&acc.secret, &acc.otp, digits),
                Algorithm::Sha512 => otti_gen::generate::<otti_gen::Sha512>(&acc.secret, &acc.otp, digits),
            }
        }
      RUST
    end

    # RFC 4226 and RFC 6238 take the truncation offset from the last HMAC byte. Upstream cuts every
    # HMAC to the 20 bytes of SHA-1 first, which gives wrong SHA-256 and SHA-512 codes.
    # TODO: Remove when https://forge.dnaka91.rocks/dnaka91/otti/src/branch/main/otti-gen/src/lib.rs is fixed.
    inreplace "otti-gen/src/lib.rs" do |s|
      s.gsub! "Result<[u8; 20], Error>", "Result<Vec<u8>, Error>"
      s.gsub! "    let mut digest = [0_u8; 20];\n\n", ""
      s.gsub! "    digest.copy_from_slice(&mac.finalize().into_bytes()[..20]);\n\n    Ok(digest)\n",
              "    Ok(mac.finalize().into_bytes().to_vec())\n"
      s.gsub! "bytes: &[u8; 20]", "bytes: &[u8]"
      s.gsub! "(bytes[19] & 0xf)", "(bytes[bytes.len() - 1] & 0xf)"
    end

    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"otti", "completions")
    (buildpath/"man").mkpath
    system bin/"otti", "manpages", buildpath/"man"
    man1.install (buildpath/"man").children
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/otti --version")

    # Test inputs of RFC 4226 (SHA-1) and RFC 6238 (SHA-256, SHA-512) with their codes for counter 1.
    alphabet = [*"A".."Z", *"2".."7"]
    base32 = lambda do |text|
      text.unpack1("B*").scan(/.{1,5}/).map { |bits| alphabet[bits.ljust(5, "0").to_i(2)] }.join
    end
    sha1_input = base32.call("1234567890" * 2)
    sha256_input = base32.call(("1234567890" * 4)[0, 32])
    sha512_input = base32.call(("1234567890" * 7)[0, 64])
    (testpath/"accounts.json").write <<~JSON
      [{"secret": "#{sha1_input}", "issuer": "Homebrew", "label": "brew",
        "digits": 6, "type": "HOTP", "algorithm": "SHA1", "counter": 1},
       {"secret": "#{sha256_input}", "issuer": "Cellar", "label": "keg",
        "digits": 8, "type": "HOTP", "algorithm": "SHA256", "counter": 1},
       {"secret": "#{sha512_input}", "issuer": "Bottle", "label": "tap",
        "digits": 8, "type": "HOTP", "algorithm": "SHA512", "counter": 1}]
    JSON

    run = lambda do |prompt, *args|
      output = +""
      PTY.spawn(bin/"otti", *args) do |r, w, pid|
        Timeout.timeout(60) do
          output << r.readpartial(4096) until output.include?(prompt)
          w.write "secret\n"
          loop { output << r.readpartial(4096) }
        end
      rescue EOFError, Errno::EIO
        nil
      ensure
        begin
          Process.kill("KILL", pid)
        rescue Errno::ESRCH
          nil
        end
        # Unread output blocks reaping on macOS until both ends are closed.
        r.close
        w.close
        Process.wait(pid)
      end
      output
    end

    assert_match "Imported 3 accounts", run.call("Store password:", "import", "and-otp", "accounts.json")
    output = run.call("Password:", "show", "homebrew")
    assert_match "Homebrew (brew)", output
    assert_match "287082", output
    assert_match "46119246", run.call("Password:", "show", "cellar")
    assert_match "90693936", run.call("Password:", "show", "bottle")
  end
end
