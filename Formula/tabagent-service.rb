# Official TabAgent Service Linux Formula template (tabagent-dev/homebrew-tap).
class TabagentService < Formula
  desc "Headless host daemon and CLI for TabAgent Service on Linux"
  homepage "https://www.tabagent.dev/"
  version "1.0.2"

  on_linux do
    on_arm do
      url "https://download.tabagent.dev/service/linux-arm64/tabagent-service_linux-arm64_10f973127.tar.gz"
      sha256 "a4467b3752e4284a42ed325a4620347a24b6c9c19e593ae12be76b92be90cd62"
    end
    on_intel do
      url "https://download.tabagent.dev/service/linux-amd64/tabagent-service_linux-amd64_10f973127.tar.gz"
      sha256 "9526ae3c8434a0a0cc3d3df88ac361238f78053bdd354cf3f8feb998d1648ee1"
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
