# Official TabAgent Desktop macOS Cask (managed by TabAgent Dashboard).
cask "tabagent-desktop" do
  arch arm: "arm64", intel: "x86_64"
  version "1.2.0"

  on_arm do
    sha256 "153d5ecab6797eedae5a282dd41056a0874adc3e94e826e6a513843e6596acb9"
  end
  on_intel do
    sha256 "f5404c0332057df323835842f54a585b2cd7d8f5a0455e5d96aef777fc4407b8"
  end

  url "https://download.tabagent.dev/desktop/#{arch}/TabAgent-Desktop_#{version}_#{arch}_b3688aa9a.dmg"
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
