# Official TabAgent Service macOS Cask (managed by TabAgent Dashboard).
require_relative "../lib/tabagent_install_lock"

cask "tabagent-service" do
  arch arm: "arm64", intel: "x86_64"
  version "1.1.0"

  on_arm do
    sha256 "c616f5a233510cb7c02c631e6afceed99dda6ae52c1112c1ef22f49ec3419170"
  end
  on_intel do
    sha256 "c356c9a4d94e2484cac47e0c3cb35f90720411a1f1383d891e414324d8a25ecf"
  end

  url "https://download.tabagent.dev/service/#{arch}/TabAgent-Service_#{version}_#{arch}_fda870e02.dmg"
  name "TabAgent Service"
  desc "Background host service and CLI for TabAgent"
  homepage "https://www.tabagent.dev/"

  depends_on macos: ">= :ventura"

  app "TabAgent Service.app"

  preflight do
    TabagentInstallLock.acquire(appdir)
  end

  postflight do
    TabagentInstallLock.launch_if_gui(appdir)
  ensure
    TabagentInstallLock.release
  end

  auto_updates true
end
