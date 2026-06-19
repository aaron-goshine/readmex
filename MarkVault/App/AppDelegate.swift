import AppKit

class AppDelegate: NSObject, NSApplicationDelegate {

    var windowController: MainWindowController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        buildMenu()
        // Always create window so there is always a visible GUI
        windowController = MainWindowController()
        windowController?.showWindow(nil)

        if let path = CommandLine.arguments.dropFirst().first {
            openFile(at: URL(fileURLWithPath: path))
        }
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        if let url = urls.first {
            openFile(at: url)
        }
    }

    func openFile(at url: URL) {
        if windowController == nil {
            windowController = MainWindowController()
        }
        windowController?.load(url: url)
        windowController?.showWindow(nil)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }

    // MARK: - Menu

    func buildMenu() {
        let mainMenu = NSMenu()

        // App menu
        let appMenuItem = NSMenuItem()
        mainMenu.addItem(appMenuItem)
        let appMenu = NSMenu()
        appMenuItem.submenu = appMenu
        appMenu.addItem(withTitle: "Quit MarkVault", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")

        // File menu
        let fileMenuItem = NSMenuItem(title: "File", action: nil, keyEquivalent: "")
        mainMenu.addItem(fileMenuItem)
        let fileMenu = NSMenu(title: "File")
        fileMenuItem.submenu = fileMenu
        fileMenu.addItem(withTitle: "Open…", action: #selector(openDocument(_:)), keyEquivalent: "o")

        // View menu with Theme submenu
        let viewMenuItem = NSMenuItem(title: "View", action: nil, keyEquivalent: "")
        mainMenu.addItem(viewMenuItem)
        let viewMenu = NSMenu(title: "View")
        viewMenuItem.submenu = viewMenu

        let themeMenu = NSMenu(title: "Theme")
        for theme in Theme.all {
            let item = NSMenuItem(
                title: theme.name,
                action: #selector(switchTheme(_:)),
                keyEquivalent: ""
            )
            item.representedObject = theme
            themeMenu.addItem(item)
        }
        let themeItem = NSMenuItem(title: "Theme", action: nil, keyEquivalent: "")
        themeItem.submenu = themeMenu
        viewMenu.addItem(themeItem)

        NSApp.mainMenu = mainMenu
    }

    @objc func openDocument(_ sender: Any?) {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.init(filenameExtension: "md")!, .init(filenameExtension: "markdown")!]
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        if panel.runModal() == .OK, let url = panel.url {
            openFile(at: url)
        }
    }

    @objc func switchTheme(_ sender: NSMenuItem) {
        guard let theme = sender.representedObject as? Theme else { return }
        ThemeManager.shared.activeTheme = theme
        windowController?.reload()
    }
}
