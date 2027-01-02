# Official TabAgent Service Linux Formula (managed by TabAgent Dashboard).
class TabagentService < Formula
  desc "Headless host daemon and CLI for TabAgent Service on Linux"
  homepage "https://www.tabagent.dev/"
  version "1.3.1"

  on_linux do
    on_arm do
      url "https://download.tabagent.dev/service/linux-arm64/tabagent-service_1.3.1_linux-arm64_a332f1065.tar.gz"
      sha256 "06b33d21b53a7d30c438ce395d3166fd5c2f1dc016a86b1bc87abd0bc2a18da8"
    end
    on_intel do
      url "https://download.tabagent.dev/service/linux-amd64/tabagent-service_1.3.1_linux-amd64_a332f1065.tar.gz"
      sha256 "b86f88d2ef6f71ca03105dba08dc33acb8c15dc4968191056bc5f278e46b5723"
    end
  end

  def install
    bin.install "tabagent"
    has_new_hostd = File.exist?("tabagent-service-hostd")
    has_legacy_hostd = File.exist?("tabagent-desktop-hostd")
    if has_new_hostd == has_legacy_hostd
      odie "Service archive must contain exactly one host daemon binary (tabagent-service-hostd or tabagent-desktop-hostd)"
    end
    bin.install(has_new_hostd ? "tabagent-service-hostd" : "tabagent-desktop-hostd")
    pkgshare.install "tabagent-service.service" if File.exist?("tabagent-service.service")
  end

  service do
    run [opt_bin/(File.exist?(opt_bin/"tabagent-service-hostd") ? "tabagent-service-hostd" : "tabagent-desktop-hostd")]
    keep_alive true
    environment_vars TABAGENT_DESKTOP_DATA_ROOT: "#{Dir.home}/.tabagent"
    log_path var/"log/tabagent-service.log"
    error_log_path var/"log/tabagent-service.err.log"
  end

  def caveats
    <<~EOS
      To start TabAgent Service now and enable automatic start at login (systemd user service):
        tabagent start
      Or manage it via Homebrew services:
        brew services start tabagent-service
      To start at boot before user login on systemd hosts, an administrator may run:
        sudo loginctl enable-linger "$USER"
    EOS
  end

  test do
    assert_match "commit:", shell_output("#{bin}/tabagent --version")
  end
end
