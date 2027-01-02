# Official TabAgent Service macOS Cask (managed by TabAgent Dashboard).
cask "tabagent-service" do
  arch arm: "arm64", intel: "x86_64"
  version "1.3.1"

  on_arm do
    sha256 "4fe1461aabeabf69ab19ad022cfbf4455fc705b5baedd56ac0c2d2157971bf3e"
  end
  on_intel do
    sha256 "0a96c3e502f935ba93db20881d69aa0aed1e07def990bec230554e57c55dc460"
  end

  url "https://download.tabagent.dev/service/#{arch}/TabAgent-Service_#{version}_#{arch}_a332f1065.dmg"
  name "TabAgent Service"
  desc "Manage and run local AI Coding Agents with TabAgent Service"
  homepage "https://www.tabagent.dev/"

  depends_on macos: ">= :ventura"

  app "TabAgent Service.app"
  binary "#{appdir}/TabAgent Service.app/Contents/MacOS/bin/tabagent"

  auto_updates true

  preflight do
    require_relative "../tabagent_install_lock"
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
