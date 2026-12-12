# Official TabAgent Desktop macOS Cask template (tabagent-dev/homebrew-tap).
cask "tabagent-desktop" do
  arch arm: "arm64", intel: "x86_64"
  version "1.0.3"

  on_arm do
    sha256 "dd49c87e52d0885ee6a882397e985e0c102fce36d691e992dc932cfdb3d2e29e"
  end
  on_intel do
    sha256 "dadc46304dc636b5c32ddb11334e72e148068a0b92ae6dc4a210d74679d7752f"
  end

  url "https://download.tabagent.dev/desktop/#{arch}/TabAgent-Desktop_#{version}_#{arch}_139615616.dmg"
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
