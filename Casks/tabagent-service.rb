# Official TabAgent Service macOS Cask (managed by TabAgent Dashboard).
require_relative "../lib/tabagent_install_lock"

cask "tabagent-service" do
  arch arm: "arm64", intel: "x86_64"
  version "1.2.0"

  on_arm do
    sha256 "8195bef1adfa9704a1d3f78530e33cb3a691f408db76506d9a05e7777789c256"
  end
  on_intel do
    sha256 "844424d9fe8540521741e8b2a897d8c4b5a6a604966af94d2244fe271212b8fb"
  end

  url "https://download.tabagent.dev/service/#{arch}/TabAgent-Service_#{version}_#{arch}_b3688aa9a.dmg"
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
