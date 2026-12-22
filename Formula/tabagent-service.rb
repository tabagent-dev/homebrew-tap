# Official TabAgent Service Linux Formula (managed by TabAgent Dashboard).
class TabagentService < Formula
  desc "Headless host daemon and CLI for TabAgent Service on Linux"
  homepage "https://www.tabagent.dev/"
  version "1.1.0"

  on_linux do
    on_arm do
      url "https://download.tabagent.dev/service/linux-arm64/tabagent-service_1.1.0_linux-arm64_fda870e02.tar.gz"
      sha256 "570aacaf4fbc1bd4482522dac3897097e6cc46f3bad3dbf930f20d97336b8db3"
    end
    on_intel do
      url "https://download.tabagent.dev/service/linux-amd64/tabagent-service_1.1.0_linux-amd64_fda870e02.tar.gz"
      sha256 "1e53a35a4e739bc739ddab3f67c0c23509e19e587d2b02b5d47e461ff1ff70b4"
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
