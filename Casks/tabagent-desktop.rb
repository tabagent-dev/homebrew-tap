# Official TabAgent Desktop macOS Cask (managed by TabAgent Dashboard).
cask "tabagent-desktop" do
  arch arm: "arm64", intel: "x86_64"
  version "1.1.0"

  on_arm do
    sha256 "22142e11eaad14f19a6aa62e8127f9457a6e311f7bb0c5c36b547c0036c7f7e9"
  end
  on_intel do
    sha256 "18742be0a03610f56e7049714b74e0ebfb44dc14caffbc681aa38d74ed10a3cb"
  end

  url "https://download.tabagent.dev/desktop/#{arch}/TabAgent-Desktop_#{version}_#{arch}_fda870e02.dmg"
  name "TabAgent Desktop"
  desc "Unified desktop workspace for your AI Coding Agents and devices"
  homepage "https://www.tabagent.dev/"

  depends_on macos: ">= :ventura"
  depends_on cask: "tabagent-service"

  app "TabAgent Desktop.app"

  auto_updates true

  zap trash: [
    "~/Library/Preferences/cn.com.tabagent.desktop.plist",
  ]
end
