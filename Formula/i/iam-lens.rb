class IamLens < Formula
  desc "Google Maps for AWS IAM"
  homepage "https://github.com/act-security-labs/iam-lens"
  url "https://registry.npmjs.org/@actsecurity/iam-lens/-/iam-lens-0.1.214.tgz"
  sha256 "4f3589ee5d75c2874bd32a959373c4b87a6a151cd3f9fda7603204c2a761c517"
  license "AGPL-3.0-or-later"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "1a27a17421eba5c8aa0557bdefb4d1265db84cbc9268658fdd6cdda009967132"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d77fcaa2315fcf5c4013eb9f5193672157945980252a21a9597ca8ef855f905e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f1ae7c49b8e2e3fcad3afedf077c67999cede3c3a146300cbcb7bf2ac996a0ba"
    sha256 cellar: :any,                 arm64_linux:   "5becaabd624c5ef87e3d1b5444193e273dd6fe67af94c2cbf642a892c24f4745"
    sha256 cellar: :any,                 x86_64_linux:  "bb1f3877513551efdfc4fc9904d8ccf9b428fbe2430b52d545451ee66ddf51d8"
  end

  depends_on "python@3.14" => :build # for node-gyp
  depends_on "iam-collect"
  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    system "npm", "install", "--offline", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # `npm install` does not run install scripts here, so build the module for SQLite storage directly.
    cd libexec/"lib/node_modules/@actsecurity/iam-lens/node_modules/better-sqlite3" do
      node_gyp = formula_opt_libexec("node")/"lib/node_modules/npm/node_modules/node-gyp/bin/node-gyp.js"
      system "node", node_gyp, "rebuild", "--release", "--nodedir=#{formula_opt_prefix("node")}",
             "--jobs=#{ENV.make_jobs}"
      mv "build/Release/better_sqlite3.node", "."
      rm_r "build"
      (Pathname.pwd/"build/Release").install "better_sqlite3.node"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/iam-lens --version")

    # Opening the SQLite storage loads the compiled module.
    system "iam-collect", "init", "--sqlite"

    output = shell_output("#{bin}/iam-lens simulate --principal arn:aws:iam::123456789012:role/ExampleRole " \
                          "--resource arn:aws:s3:::example-bucket/secret-file.txt " \
                          "--action s3:GetObject 2>&1", 1)
    assert_match "Unable to find account ID for resource", output
    assert_path_exists testpath/"iam-data.sqlite"
  end
end
