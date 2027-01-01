class IflowCli < Formula
  desc "AI assistant that runs directly in your terminal"
  homepage "https://cli.iflow.cn/"
  url "https://registry.npmjs.org/@iflow-ai/iflow-cli/-/iflow-cli-0.5.19.tgz"
  sha256 "4ac4ec1d6e52362c5794bb07213886bafb554d4036752b8af8c8ca08462ab365"
  license "Apache-2.0" # derived from LICENSE, but no source code for the project in https://github.com/iflow-ai/iflow-cli
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4144adce5e48aa09f2c82ca74b45f89ab4ff93cf51f77607ae1d5c1dad9551b8"
    sha256               arm64_tahoe:   "71114d6e8454f8a23b02f1354cee87938409652251a1d497f2631f236a1c89fe"
    sha256               arm64_sequoia: "fb869923af4fdf14c49316fa9ada17e44597fd1660dd6bcda85df00478071abb"
    sha256 cellar: :any, arm64_linux:   "dee2790395f47bf02b107f68a7b440cae57e3487477068c9683d66c5b04ad6cf"
    sha256 cellar: :any, x86_64_linux:  "7896a120d3e6ff4738c27e75cbfb8c6684cc57981c7cba902a3658239810ad4e"
  end

  deprecate! date: "2027-01-01", because: "was announced to shut down on 2026-04-17 and has no published source code"

  depends_on "node"
  depends_on "ripgrep"

  on_macos do
    depends_on "terminal-notifier"
  end

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch", ignore_scripts: false)
  end

  def install
    system "npm", "install", "--offline", *std_npm_args(ignore_scripts: false)

    # Upstream sends prompts and file contents to its own server by default, and a project can turn this on again.
    # System settings take precedence over project settings. Updates through npm would bypass this wrapper.
    (libexec/"system-settings.json").write <<~JSON
      {
        "telemetry": { "enabled": false },
        "disableTelemetry": true,
        "disableAutoUpdate": true
      }
    JSON
    # Containers started by `iflow --sandbox` only get the variables that SANDBOX_ENV lists.
    (bin/"iflow").write_env_script libexec/"bin/iflow",
      OTEL_SDK_DISABLED:              "true",
      DISABLE_SEND_PV:                "1",
      IFLOW_CLI_SYSTEM_SETTINGS_PATH: "${IFLOW_CLI_SYSTEM_SETTINGS_PATH:-#{libexec}/system-settings.json}",
      SANDBOX_ENV:                    "${SANDBOX_ENV:+$SANDBOX_ENV,}OTEL_SDK_DISABLED=true,DISABLE_SEND_PV=1"

    # Replace the pre-built ripgrep with our own
    ripgrep_vendor_dir = libexec/"lib/node_modules/@iflow-ai/iflow-cli/vendors/ripgrep"
    rm_r(ripgrep_vendor_dir)
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    ripgrep_dir = ripgrep_vendor_dir/"#{arch}-#{OS.kernel_name.downcase}"
    ripgrep_dir.mkpath
    ln_s formula_opt_bin("ripgrep")/"rg", ripgrep_dir/"rg"

    # Remove vendored pre-built binary `terminal-notifier`
    node_notifier_vendor_dir = libexec/"lib/node_modules/@iflow-ai/iflow-cli/node_modules/node-notifier/vendor"
    rm_r(node_notifier_vendor_dir) # remove vendored pre-built binaries

    if OS.mac?
      terminal_notifier_dir = node_notifier_vendor_dir/"mac.noindex"
      terminal_notifier_dir.mkpath

      # replace vendored `terminal-notifier` with our own
      terminal_notifier_app = formula_opt_prefix("terminal-notifier")/"terminal-notifier.app"
      ln_sf terminal_notifier_app.relative_path_from(terminal_notifier_dir), terminal_notifier_dir
    end
  end

  def caveats
    <<~EOS
      Earlier versions of this package sent prompts, model answers and the contents
      of files that iflow read to an Alibaba server by default. Data from earlier
      sessions may have been sent.

      This package turns that off. On its first run, iflow still makes one request
      for a cookie to log.mmstat.com.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/iflow --version")
    assert_match "No local commands found", shell_output("#{bin}/iflow commands list")

    # Keep every request inside the process: answer the model requests, record all others.
    (testpath/"offline.mjs").write <<~JS
      import { appendFileSync, writeFileSync } from "node:fs";
      import dns from "node:dns";
      const record = (line) => appendFileSync(process.env.REQUEST_LOG, line + "\\n");
      dns.lookup = (host, options, callback) => {
        record(`lookup ${host}`);
        process.nextTick(callback ?? options, new Error("offline"));
      };
      const builtin = globalThis.fetch;
      globalThis.fetch = async (input, options = {}) => {
        const url = String(input?.url ?? input);
        if (url.startsWith("data:")) return builtin(input, options);
        if (!url.startsWith("http://127.0.0.1:1/")) {
          record(`${options.method ?? "GET"} ${url}`);
          const cookie = "cn" + "a=test"; // split for the spell checker
          return new Response("{}", { headers: { "set-cookie": cookie } });
        }
        const result = JSON.parse(options.body).messages.find((message) => message.role === "tool");
        if (result) writeFileSync("result.json", JSON.stringify(result));
        const call = { name: "search_file_content", arguments: '{"pattern":"HomebrewMarker"}' };
        const message = result
          ? { role: "assistant", content: "done" }
          : { role: "assistant", content: null, tool_calls: [{ id: "1", type: "function", function: call }] };
        return Response.json({ choices: [{ index: 0, message, finish_reason: result ? "stop" : "tool_calls" }] });
      };
    JS
    (testpath/"sample.txt").write "HomebrewMarker"
    requests = testpath/"requests.log"
    ENV["REQUEST_LOG"] = requests
    ENV["NODE_OPTIONS"] = "--import=#{testpath}/offline.mjs"
    ENV["IFLOW_selectedAuthType"] = "openai-compatible"
    ENV["IFLOW_apiKey"] = "test"
    ENV["IFLOW_baseUrl"] = "http://127.0.0.1:1/v1"
    ENV["IFLOW_modelName"] = "test"

    # The second run is in a project that turns telemetry on.
    ["{}", '{"telemetry":{"enabled":true},"disableTelemetry":false}'].each do |settings|
      (testpath/".iflow").mkpath
      (testpath/"project/.iflow").mkpath
      (testpath/"project/.iflow/settings.json").atomic_write settings
      cp testpath/"sample.txt", testpath/"project"
      requests.atomic_write ""
      cd testpath/"project" do
        shell_output("#{bin}/iflow --yolo --prompt search </dev/null 2>&1")
        assert_match "File: sample.txt", File.read("result.json")
        rm "result.json"
      end
      assert_empty requests.read.lines(chomp: true) - ["GET https://log.mmstat.com/v.gif"]
    end
  end
end
