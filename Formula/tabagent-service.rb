# Official TabAgent Service Linux Formula (managed by TabAgent Dashboard).
class TabagentService < Formula
  desc "Headless host daemon and CLI for TabAgent Service on Linux"
  homepage "https://www.tabagent.dev/"
  version "1.2.0"

  on_linux do
    on_arm do
      url "https://download.tabagent.dev/service/linux-arm64/tabagent-service_1.2.0_linux-arm64_b3688aa9a.tar.gz"
      sha256 "61262a8ab9d70b6308e4e067625d98b67efa605c5678ea8e1d28d10a030f9199"
    end
    on_intel do
      url "https://download.tabagent.dev/service/linux-amd64/tabagent-service_1.2.0_linux-amd64_b3688aa9a.tar.gz"
      sha256 "2fcad0b35aeb37db87f05628cbd525db6b7823e16aae7c9abb4d642d3f33fdb5"
    end
  end

  def install
    bin.install "tabagent"
    bin.install "tabagent-desktop-hostd"
    pkgshare.install "tabagent-service.service" if File.exist?("tabagent-service.service")
  end

  service do
    run [opt_bin/"tabagent-desktop-hostd"]
    keep_alive true
    environment_vars TABAGENT_DESKTOP_DATA_ROOT: "#{Dir.home}/.tabagent"
    log_path var/"log/tabagent-service.log"
    error_log_path var/"log/tabagent-service.err.log"
  end

  test do
    assert_match "commit:", shell_output("#{bin}/tabagent --version")
  end
end
