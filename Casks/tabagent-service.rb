# Official TabAgent Service macOS Cask template (tabagent-dev/homebrew-tap).
cask "tabagent-service" do
  arch arm: "arm64", intel: "x86_64"
  version "1.0.3"

  on_arm do
    sha256 "3a96fd77783b03bdb5864de30f30583bd9120fc3ed4c8ee77056ea71c42fffe2"
  end
  on_intel do
    sha256 "64c2fb0dfb23fab9a89c088e73bdacb750a00103577af272bdac3b568cdcd2e8"
  end

  url "https://download.tabagent.dev/service/#{arch}/TabAgent-Service_#{version}_#{arch}_139615616.dmg"
  name "TabAgent Service"
  desc "Manage and run local AI Coding Agents with TabAgent Service"
  homepage "https://www.tabagent.dev/"

  depends_on macos: ">= :ventura"

  app "TabAgent Service.app"
  binary "#{appdir}/TabAgent Service.app/Contents/MacOS/bin/tabagent"

  auto_updates true

  preflight do
    require File.expand_path("tabagent_install_lock", __dir__)
    TabagentInstallLock.hold!(File.join(appdir.to_s, "TabAgent Service.app"))
  end

  postflight do
    app_path = File.join(appdir.to_s, "TabAgent Service.app")
    if File.directory?(app_path) && ENV["TABAGENT_SKIP_AUTOSTART"] != "1"
      has_gui = system("/bin/launchctl", "print", "gui/#{Process.uid}", out: File::NULL, err: File::NULL)
      if has_gui
        system("/usr/bin/open", "-g", "-a", app_path, "--args", "--background")
      else
        opoo "TabAgent Service installed; open it from a macOS graphical session to start the background service and enable launch at login."
      end
    end
  end

  zap trash: [
    "~/Library/LaunchAgents/cn.com.tabagent.agent.host.plist",
  ]
end
