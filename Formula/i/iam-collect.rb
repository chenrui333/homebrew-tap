class IamCollect < Formula
  desc "Collect IAM information from all your AWS organization, accounts, and resources"
  homepage "https://github.com/act-security-labs/iam-collect"
  url "https://registry.npmjs.org/@actsecurity/iam-collect/-/iam-collect-0.1.244.tgz"
  sha256 "aaac67e627d114bc7a46823d297ab92ebe489e58f3490ed2d458e83368d07e3a"
  license "AGPL-3.0-or-later"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c27b74e516bff34654ac555b179e2173b1d5cad4b7ebdc405fa7950380906411"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "0dbcf94b602e3fbce832e59f0d5ea9f6fe68614e4ee0f974450358ae732f0abd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "83a1f3f171140ece088e897a698732c4f68165589fd046f10671745e466eac64"
    sha256 cellar: :any,                 arm64_linux:   "b3c7894ae8664ca5e6c6d546e7fe0ec50bba29c382fc50753873ece7414dbade"
    sha256 cellar: :any,                 x86_64_linux:  "43b404e78d06820aa34075c7f8d0def2d6dfa2d174d102ad275e5d1be6e01431"
  end

  depends_on "python@3.14" => :build # for node-gyp
  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    system "npm", "install", "--offline", *std_npm_args
    # npm tarballs ship a stale generated version file; align CLI output with package.json.
    version_regexp = /IAM_COLLECT_VERSION = '[^']+';/
    inreplace libexec/"lib/node_modules/@actsecurity/iam-collect/dist/cjs/config/version.js",
              version_regexp, "IAM_COLLECT_VERSION = '#{version}';"
    inreplace libexec/"lib/node_modules/@actsecurity/iam-collect/dist/esm/config/version.js",
              version_regexp, "IAM_COLLECT_VERSION = '#{version}';"
    bin.install_symlink libexec.glob("bin/*")

    # `npm install` does not run install scripts here, so build the module for SQLite storage directly.
    cd libexec/"lib/node_modules/@actsecurity/iam-collect/node_modules/better-sqlite3" do
      node_gyp = formula_opt_libexec("node")/"lib/node_modules/npm/node_modules/node-gyp/bin/node-gyp.js"
      system "node", node_gyp, "rebuild", "--release", "--nodedir=#{formula_opt_prefix("node")}",
             "--jobs=#{ENV.make_jobs}"
      mv "build/Release/better_sqlite3.node", "."
      rm_r "build"
      (Pathname.pwd/"build/Release").install "better_sqlite3.node"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/iam-collect --version")

    system bin/"iam-collect", "init", "--sqlite"
    system bin/"iam-collect", "index"
    (testpath/"sqlite.js").write <<~JS
      const { DatabaseSync } = require("node:sqlite");
      const [action, file] = process.argv.slice(2);
      const db = new DatabaseSync(file);
      if (action === "add") db.exec("INSERT INTO account_metadata VALUES ('aws', '123456789012', 'brew', '{}')");
      else console.log(db.prepare("SELECT account_id FROM account_metadata").get().account_id);
    JS
    node = formula_opt_bin("node")/"node"
    system node, "sqlite.js", "add", "iam-data.sqlite"
    system bin/"iam-collect", "merge-databases", "--target-database", "all.sqlite",
           "--source-databases", "iam-data.sqlite"
    assert_equal "123456789012", shell_output("#{node} sqlite.js show all.sqlite").strip

    # Skip the EC2 instance metadata provider so the credential chain fails without network access.
    ENV["AWS_EC2_METADATA_DISABLED"] = "true"
    assert_match "Could not load credentials from any providers", shell_output("#{bin}/iam-collect download 2>&1", 1)
  end
end
