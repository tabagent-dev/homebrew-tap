# Official TabAgent Desktop macOS Cask (managed by TabAgent Dashboard).
cask "tabagent-desktop" do
  arch arm: "arm64", intel: "x86_64"
  version "1.3.1"

  on_arm do
    sha256 "30ebe17b97fd91234f1feb935e4f3bedff9b94d252201b5c33c9595faf03f2d5"
  end
  on_intel do
    sha256 "51315e571e38cfba88b8bd1378470b18059c6cdf5be9e703b07938e0d8e3ea13"
  end

  url "https://download.tabagent.dev/desktop/#{arch}/TabAgent-Desktop_#{version}_#{arch}_a332f1065.dmg"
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
