# Official TabAgent Service Linux Formula template (tabagent-dev/homebrew-tap).
class TabagentService < Formula
  desc "Headless host daemon and CLI for TabAgent Service on Linux"
  homepage "https://www.tabagent.dev/"
  version "1.0.3"

  on_linux do
    on_arm do
      url "https://download.tabagent.dev/service/linux-arm64/tabagent-service_1.0.3_linux-arm64_139615616.tar.gz"
      sha256 "b2fb50aac0b5730cd8ceed8510b7c76ba0d6e9ddb093505e3953ff8dd91ca970"
    end
    on_intel do
      url "https://download.tabagent.dev/service/linux-amd64/tabagent-service_1.0.3_linux-amd64_139615616.tar.gz"
      sha256 "0bbacfad6435587db86d073d340752977942d7d7d14899c7bf4a3c5c1d5f5a1b"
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
