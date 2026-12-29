class Flameshow < Formula
  include Language::Python::Virtualenv

  desc "Terminal flame graph viewer"
  homepage "https://github.com/laixintao/flameshow"
  url "https://github.com/laixintao/flameshow/archive/refs/tags/v1.1.5.tar.gz"
  sha256 "b107b05bfe1ff72e742dc78d4ec72493a3d3f9e4b75fc702773863e8c26e49e8"
  # The flamegraph-textual library is GPL-3.0.
  license all_of: ["MIT", "GPL-3.0-only"]
  revision 1
  head "https://github.com/laixintao/flameshow.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7e5153cf8d870ce509899c974f8e9ec702371701dac44a1fdc3908c557a14b7e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "3d9efcd8bf76dbb97a2f8c9f5a8f95c7530cde59897898c5b14ab01a73816714"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b079222d7dc3908771abd63ed151842eca3b3c11e7c80de521a5f939b1bb0e8d"
    sha256 cellar: :any,                 arm64_linux:   "c3baf5ac1b6e907070031405ab89a4f3e503b3caceca8c8f7cffc1ef93b6c256"
    sha256 cellar: :any,                 x86_64_linux:  "02276862ca3474ce78dcf62d97569ff2c20117d2aa30ca02c5de56385885a23b"
  end

  # The native parser in protobuf 4 cannot be loaded by Python 3.14 or newer.
  # TODO: Use the latest Python once flameshow and flamegraph-textual allow protobuf 5 or newer.
  depends_on "python@3.13"

  pypi_packages extra_packages: %w[
    calver coherent-licensed flit-core hatchling packaging pathspec pluggy poetry-core setuptools setuptools-scm
    tomlkit trove-classifiers vcs-versioning
  ]

  resource "calver" do
    url "https://files.pythonhosted.org/packages/4a/96/0c57e3e228ffc54074867406b659b197678674f1f0bf600d114965289834/calver-2025.10.20.tar.gz"
    sha256 "c98b376c2424642224d456b2f70c51402343e008c63d204634665e1a2a2835f5"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "coherent-licensed" do
    url "https://files.pythonhosted.org/packages/cd/e9/63d2dcccb5496cc99d96f29a8a5f3e2c6ed0bba7fedb840862f92816ee17/coherent_licensed-0.5.2.tar.gz"
    sha256 "d8071403ce742d3ac3592ddc4fb7057a46caffb415b928b4d52802e5f208416d"
  end

  resource "flamegraph-textual" do
    url "https://files.pythonhosted.org/packages/6e/11/64a977d1b70f55105978f641282926b48c881d2be0ccfb2a9c32e224647f/flamegraph_textual-0.1.2.tar.gz"
    sha256 "0d9e489120e3144be00a7a7eee85908c4256a613a8dd6099552d7c132c3dfe22"
  end

  resource "flit-core" do
    url "https://files.pythonhosted.org/packages/69/59/b6fc2188dfc7ea4f936cd12b49d707f66a1cb7a1d2c16172963534db741b/flit_core-3.12.0.tar.gz"
    sha256 "18f63100d6f94385c6ed57a72073443e1a71a4acb4339491615d0f16d6ff01b2"
  end

  resource "hatchling" do
    url "https://files.pythonhosted.org/packages/7a/f1/e47b937226ae3b093bbd0132eb0b7ee5bfad12c2b5324afd10ae49946b05/hatchling-1.33.0.tar.gz"
    sha256 "4c422bd4d554fcff5de5b73e9596f85e41e9f97f7e553d8f7595ecb31a627bef"
  end

  resource "importlib-metadata" do
    url "https://files.pythonhosted.org/packages/a6/91/0ef39e4ef4407de276289a3759977ac3a8cc546f59c55d725750eae3f41b/importlib_metadata-10.2.0.tar.gz"
    sha256 "9413a2029fd9ca5669d27f1386071bbfe3c7ebca0545692ec975088241fe1d79"
  end

  resource "iteround" do
    url "https://files.pythonhosted.org/packages/26/c7/68d920f791cd99919d82dd6db9fc0aca3790dc8d67c69b559a447ca2a914/iteround-1.0.4-py3-none-any.whl"
    sha256 "17947dd5479177e6fb186b0a3d5d594b55eedea14dc722c6da7e84bbed45f5b2"
  end

  resource "lazy-importer" do
    url "https://files.pythonhosted.org/packages/d9/23/d2c8308466a6831043ac3518e480c2e1a06b21a13e0a8f6542ab29cf592a/lazy_importer-0.1.0.tar.gz"
    sha256 "b2e296716ce015c0cd80e57b940e52727c5b934b34b8656d5ce06bdd0ee5fbdd"
  end

  resource "linkify-it-py" do
    url "https://files.pythonhosted.org/packages/eb/8a/96f4a7347bf753e2b383d4b6234ad3a913549015472884c85ff3705b6663/linkify_it_py-2.2.3.tar.gz"
    sha256 "a0b0f5a80780d0898e414976c3f1aebba64247f2cdcefaa3f9565a8e1af7a767"
  end

  resource "markdown-it-py" do
    url "https://files.pythonhosted.org/packages/d6/42/7307c420a8571c10f5a10ecc9f5cccbb433093f4ba69e03f32efb09e05e6/markdown_it_py-4.4.0.tar.gz"
    sha256 "fd3818d620986c906b06e15cd8d2013a55fe58c948ce1fe6f2ebf926145a0503"
  end

  resource "mdit-py-plugins" do
    url "https://files.pythonhosted.org/packages/29/89/fdbd5e6b47375564709eacb00d1c546e5f707d2a4e834e40ba8e7f77460d/mdit_py_plugins-0.8.0.tar.gz"
    sha256 "7a6e8cfb7e01906ea60ac6d81b2375090a06e32484fcf2f6aa55dd56b00c3c26"
  end

  resource "mdurl" do
    url "https://files.pythonhosted.org/packages/d6/54/cfe61301667036ec958cb99bd3efefba235e65cdeb9c84d24a8293ba1d90/mdurl-0.1.2.tar.gz"
    sha256 "bb413d29f5eea38f31dd4754dd7377d4465116fb207585f97bf925588687c1ba"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "pathspec" do
    url "https://files.pythonhosted.org/packages/5a/82/42f767fc1c1143d6fd36efb827202a2d997a375e160a71eb2888a925aac1/pathspec-1.1.1.tar.gz"
    sha256 "17db5ecd524104a120e173814c90367a96a98d07c45b2e10c2f3919fff91bf5a"
  end

  resource "pluggy" do
    url "https://files.pythonhosted.org/packages/bf/db/7fc19e6f2dc92a966727031389fc2e08b558f0f25eb7403c1119ad4713cd/pluggy-1.7.0.tar.gz"
    sha256 "d1eaa46ebb595891b860ab086b4d09c8588af65ebd4361b8e8f4bb8920b90ba8"
  end

  resource "poetry-core" do
    url "https://files.pythonhosted.org/packages/42/b5/50f1fda26c4fe5b1d6ce5cdf0391bdfa1ca12fdcb8ad68344d5cf678fc90/poetry_core-2.5.0.tar.gz"
    sha256 "81d04c9253b19d0604718268d781867c8f7b2128e5b25bbf1e84141eec6b89c4"
  end

  resource "protobuf" do
    url "https://files.pythonhosted.org/packages/d9/8e/d08c41a8c004e1d437ef467e7c4f9c3295cd784eba48ed5d1d01f94b1dad/protobuf-4.25.9.tar.gz"
    sha256 "b0dc7e7c68de8b1ce831dacb12fb407e838edbb8b6cc0dc3a2a6b4cbf6de9cff"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/79/ed/5d12f19e8ad5e6a2ba0e1e10cdb1de6ee77a266065dc893645412aeb82bc/pygments-2.21.1.tar.gz"
    sha256 "53c6f74de0141a082ac434e208b3f467b4698804b75b40e5e1570f331b04243d"
  end

  resource "rich" do
    url "https://files.pythonhosted.org/packages/ab/3a/0316b28d0761c6734d6bc14e770d85506c986c85ffb239e688eeaab2c2bc/rich-13.9.4.tar.gz"
    sha256 "439594978a49a09530cff7ebc4b5c7103ef57baf48d5ea3184f21d9a2befa098"
  end

  resource "setuptools" do
    url "https://files.pythonhosted.org/packages/70/b3/c19426f783614d625699a4b247faf628ea9ab1db228674491767b417f9e1/setuptools-84.2.1.tar.gz"
    sha256 "3ff8b3b5492a0aa66960f4419365a86b84e013070d4313e4d4a6894f5d64d6bc"
  end

  resource "setuptools-scm" do
    url "https://files.pythonhosted.org/packages/85/d8/fc143f88819ccf10ba2388ba86732ee2de193e578234e25a783f6cc14bf7/setuptools_scm-10.3.4.tar.gz"
    sha256 "a69f28bfc245608781205e912faae437c2b2165773afa4e7b979d77447a69dd2"
  end

  resource "textual" do
    url "https://files.pythonhosted.org/packages/46/47/dda242d5de6dea10b64e118b194fb0934b84b28555783b1e7f04c25a0289/textual-0.37.1.tar.gz"
    sha256 "0498894da7f4af5cac62d99e412e9d813e784f7a87834dd29aa656d31d068760"
  end

  resource "tomlkit" do
    url "https://files.pythonhosted.org/packages/c9/85/4a7c68111c057a6498f5bc721ef93b388b420bb31d7020759f18a5f0c2ec/tomlkit-0.15.3.tar.gz"
    sha256 "b3c3020ec1a4bd469d12e31fb4da938e7f6ba758cdbec3fd9047db63120eaf81"
  end

  resource "trove-classifiers" do
    url "https://files.pythonhosted.org/packages/bf/93/af436dfaa845cab5d96f0adbc1e4f3730532d37fa249e4eb796fb1d7fc82/trove_classifiers-2026.9.21.13.tar.gz"
    sha256 "0a9ebc8d4e2f3e8a22848c5258033035bec17a3012ac3fea16dbaa764489eb71"
  end

  resource "typing-extensions" do
    url "https://files.pythonhosted.org/packages/f6/cc/6253133b5bb138fc3306cebfbda2c520f545d36b5be2c7255cc528bb45d6/typing_extensions-4.16.0.tar.gz"
    sha256 "dc983d19a509c94dba722ee6abd33940f7c05a89e243c47e907eb4db6f1a43e5"
  end

  resource "vcs-versioning" do
    url "https://files.pythonhosted.org/packages/ad/e7/2a691db7d076b75d099fdba1a14cd966931f2aeb591e77f6d22f15097326/vcs_versioning-2.6.0.tar.gz"
    sha256 "22e9159288e2d8bca2fa6f6c31c34c9c66aec157f60e9e526f5d160d2516d60f"
  end

  resource "zipp" do
    url "https://files.pythonhosted.org/packages/18/05/ba1458dee0ac485b2a01071c1b88f5199fe878a485df482e10e1ef2205cc/zipp-4.1.2.tar.gz"
    sha256 "cf474b90b07ea932637e17c6b9479de2b2882900b0d311bdaf4f5c000a15a97f"
  end

  # The flamegraph-textual and protobuf packages leave their license texts out.
  resource "gpl-license" do
    url "https://raw.githubusercontent.com/spdx/license-list-data/d46e94e2c78ceede1cfc63cfa0396472d2798d4c/text/GPL-3.0-only.txt"
    sha256 "fb981668c18a279e285fc4d83fba1e836cc84dd4daa73c9697d3cfd2d8aca6e0"

    livecheck do
      skip "License text, not a package"
    end
  end

  resource "protobuf-license" do
    url "https://raw.githubusercontent.com/protocolbuffers/protobuf/081fbf471d9ee13a1d95c652796655e62d599c07/LICENSE"
    sha256 "6e5e117324afd944dcf67f36cf329843bc1a92229a8cd9bb573d7a83130fea7d"

    livecheck do
      skip "License text, not a package"
    end
  end

  deny_network_access!

  def install
    build_resources = %w[
      flit-core coherent-licensed packaging pathspec poetry-core setuptools calver tomlkit trove-classifiers
      vcs-versioning setuptools-scm pluggy hatchling
    ]

    venv = virtualenv_create(libexec, "python3.13")
    build_resources.each do |name|
      venv.pip_install resource(name), build_isolation: false
    end
    packages = resources.reject { |r| [*build_resources, "gpl-license", "protobuf-license"].include?(r.name) }
    venv.pip_install packages, build_isolation: false
    venv.pip_install_and_link buildpath, build_isolation: false

    resource("gpl-license").stage { (doc/"licenses/flamegraph-textual").install "GPL-3.0-only.txt" => "LICENSE" }
    resource("protobuf-license").stage { (doc/"licenses/protobuf").install "LICENSE" }

    generate_completions_from_executable(bin/"flameshow", shell_parameter_format: :click)
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/flameshow --version")
    output = shell_output("#{bin}/flameshow missing.txt 2>&1", 2)
    assert_match "No such file or directory", output

    (testpath/"stacks.txt").write("main;parse;read 3\nmain;render 5\n")
    (testpath/"parse.py").write <<~PYTHON
      from flamegraph_textual.parsers import parse
      from google.protobuf.internal import api_implementation

      profile = parse(open("stacks.txt", "rb").read(), "stacks.txt")
      main = profile.root_stack.children[0]
      assert profile.root_stack.values == [8]
      assert sorted(frame.name for frame in main.children) == ["parse", "render"]
      assert api_implementation.Type() == "upb"
    PYTHON
    system libexec/"bin/python", "parse.py"

    output = +""
    r, w, pid = PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
                          "stty rows 40 cols 120; exec #{bin}/flameshow stacks.txt")
    begin
      Timeout.timeout(60) do
        output << r.readpartial(4096) until output.include?("render") && output.include?("Switch")
      end
    rescue EOFError, Errno::EIO, Timeout::Error
      nil
    ensure
      Process.kill "KILL", pid
      r.close
      w.close
      Process.wait pid
    end
    assert_match "render", output
    assert_match "Switch", output
  end
end
