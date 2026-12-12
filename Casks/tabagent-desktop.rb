# Official TabAgent Desktop macOS Cask template (tabagent-dev/homebrew-tap).
cask "tabagent-desktop" do
  arch arm: "arm64", intel: "x86_64"
  version "1.0.2"

  on_arm do
    sha256 "0886c45039d37bbc6c44b5bdd8cb7e2cae2357804a1a89365f6d3031e835341f"
  end
  on_intel do
    sha256 "3be28ac37b42b352e592f380c109060647a89a300b0125c8c7ecb89e4876f5af"
  end

  url "https://download.tabagent.dev/desktop/#{arch}/tabagent-client_#{arch}_10f973127.dmg"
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
