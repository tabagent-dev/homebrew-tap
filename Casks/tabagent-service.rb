# Official TabAgent Service macOS Cask template (tabagent-dev/homebrew-tap).
cask "tabagent-service" do
  arch arm: "arm64", intel: "x86_64"
  version "1.0.2"

  on_arm do
    sha256 "bdc252259265a493195eaea5e6304a21fec27af89f16cae2a01c57a1a6c65768"
  end
  on_intel do
    sha256 "f6e0ff560d2af32301149bd93b490a002be49bc389b018404cee2d9d1770d718"
  end

  url "https://download.tabagent.dev/service/#{arch}/TabAgentService_#{version}_#{arch}_10f973127.dmg"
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
