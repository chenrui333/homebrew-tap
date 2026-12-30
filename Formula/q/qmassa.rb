class Qmassa < Formula
  desc "TUI for displaying GPUs usage stats on Linux"
  homepage "https://github.com/ulissesf/qmassa"
  url "https://github.com/ulissesf/qmassa/archive/refs/tags/qmassa-v2.2.0.tar.gz"
  sha256 "9a92521224bdb16e480fe1631e86832e8ecc99e9b4e09c6da55a567227a5bf48"
  license "Apache-2.0"
  head "https://github.com/ulissesf/qmassa.git", branch: "main"

  # Upstream also tags `qmlib` and `qmmd`, for example `qmlib-v2.3.0`.
  livecheck do
    url :stable
    regex(/^qmassa[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a3c0d613e10b5ded91b8b4526483b626a7aecccc7fccff5cfae4d0ed75682d64"
    sha256 cellar: :any, arm64_linux:  "b4dfc380151fb62c4199ec50575d6e0070d26d83e944974902be8536f9e80bef"
    sha256 cellar: :any, x86_64_linux: "9d2cda55963a3657dfbe73ed669000d1cb44c381382fd0359511f5f1400a5633"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on :linux
  depends_on "systemd" # for `libudev`

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "qmassa")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/qmassa --version")

    # Plot recorded stats, because the test machine may have no GPU.
    args = { ms_interval: 1000, nr_iterations: 2, all_clients: false, group_by_pid: false,
             show_pciid: false, all_sensors: false, no_tui: true }
    states = [25.0, 75.0].each_with_index.map do |usage, index|
      stats = { mem_info: [], eng_usage: { render: [usage] }, freqs: [], power: [], temps: [], fans: [] }
      device = { pci_dev: "gpu0", pci_id: "", vdr_dev: "", revision: "", dev_type: "Unknown", drv_name: "",
                 dev_nodes: "card0", eng_names: ["render"], freq_limits: [], dev_stats: stats, clis_stats: [] }
      { timestamps: [(index + 1) * 1000], devs_state: [device] }
    end
    (testpath/"stats.json").write [version.major_minor.to_s, args, *states].map { |line| "#{line.to_json}\n" }.join

    system bin/"qmassa", "plot", "--json-file", "stats.json", "--out-prefix", "chart"
    chart = (testpath/"chart-gpu0-engines.svg").read
    assert_match "gpu0 - Engines Usage", chart
    assert_match "RENDER", chart
  end
end
