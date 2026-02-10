import Cocoa
import FinderSync

class FinderSync: FIFinderSync {

    override init() {
        super.init()
        FIFinderSyncController.default().directoryURLs = [URL(fileURLWithPath: "/")]
    }

    // MARK: - Context Menu

    override func menu(for menuKind: FIMenuKind) -> NSMenu? {
        let menu = NSMenu(title: "FinderTools")

        switch menuKind {
        case .contextualMenuForContainer:
            menu.addItem(makeItem("Open in Ghostty", action: #selector(openGhosttyHere(_:)),
                                  image: appIcon(bundleID: "com.mitchellh.ghostty")))
            menu.addItem(makeItem("Open in Code", action: #selector(openInCode(_:)),
                                  image: appIcon(bundleID: "com.microsoft.VSCode")))
            menu.addItem(makeItem("New Text File", action: #selector(newTextFile(_:)),
                                  image: makeMenuImage(systemName: "doc.badge.plus")))

            let shortcutsItem = NSMenuItem(title: "Shortcuts", action: nil, keyEquivalent: "")
            shortcutsItem.image = makeMenuImage(systemName: "keyboard")
            shortcutsItem.submenu = shortcutsMenu()
            menu.addItem(shortcutsItem)

        case .contextualMenuForItems:
            let items = FIFinderSyncController.default().selectedItemURLs() ?? []
            let dirs = items.filter { (try? $0.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory == true }

            guard !dirs.isEmpty else { return nil }

            menu.addItem(makeItem("Open in Ghostty", action: #selector(openSelectedInGhostty(_:)),
                                  image: appIcon(bundleID: "com.mitchellh.ghostty")))
            menu.addItem(makeItem("Open in Code", action: #selector(openSelectedInCode(_:)),
                                  image: appIcon(bundleID: "com.microsoft.VSCode")))

        default:
            return nil
        }

        return menu
    }

    private func makeItem(_ title: String, action: Selector, image: NSImage?) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
        item.image = image
        return item
    }

    private func appIcon(bundleID: String) -> NSImage? {
        guard let appURL = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) else { return nil }
        let icon = NSWorkspace.shared.icon(forFile: appURL.path)
        icon.size = NSSize(width: 16, height: 16)
        return icon
    }

    private func makeMenuImage(systemName: String) -> NSImage? {
        let palette = NSImage.SymbolConfiguration(paletteColors: [.white])
        let size = NSImage.SymbolConfiguration(pointSize: 14, weight: .regular)
        let config = palette.applying(size)
        return NSImage(systemSymbolName: systemName, accessibilityDescription: nil)?
            .withSymbolConfiguration(config)
    }

    private func shortcutsMenu() -> NSMenu {
        let sub = NSMenu()
        let shortcuts: [(String, String)] = [
            ("Show/Hide Hidden Files", "⌘⇧."),
            ("New Folder", "⌘⇧N"),
            ("Duplicate", "⌘D"),
            ("Get Info", "⌘I"),
            ("Move to Trash", "⌘⌫"),
            ("Quick Look", "Space"),
            ("Go to Parent Folder", "⌘↑"),
            ("Go to Applications", "⌘⇧A"),
            ("Go to Home", "⌘⇧H"),
            ("Go to Desktop", "⌘⇧D"),
            ("Go to Folder…", "⌘⇧G"),
            ("View as Icons", "⌘1"),
            ("View as List", "⌘2"),
            ("View as Columns", "⌘3"),
            ("View as Gallery", "⌘4"),
        ]
        for (action, keys) in shortcuts {
            let item = NSMenuItem(title: "\(action)    \(keys)", action: nil, keyEquivalent: "")
            item.isEnabled = false
            sub.addItem(item)
        }
        return sub
    }

    // MARK: - Actions

    @objc func openGhosttyHere(_ sender: NSMenuItem) {
        guard let target = FIFinderSyncController.default().targetedURL() else { return }

        let ghosttyURL = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.mitchellh.ghostty")
        ?? URL(fileURLWithPath: "/Applications/Ghostty.app")

        let config = NSWorkspace.OpenConfiguration()
        config.arguments = ["--working-directory=\(target.path)"]
        config.createsNewApplicationInstance = true

        NSWorkspace.shared.openApplication(at: ghosttyURL, configuration: config)
    }

    @objc func openInCode(_ sender: NSMenuItem) {
        guard let target = FIFinderSyncController.default().targetedURL() else { return }

        let codeURL = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.microsoft.VSCode")
            ?? URL(fileURLWithPath: "/Applications/Visual Studio Code.app")

        let config = NSWorkspace.OpenConfiguration()
        config.arguments = [target.path]

        NSWorkspace.shared.openApplication(at: codeURL, configuration: config)
    }

    @objc func openSelectedInGhostty(_ sender: NSMenuItem) {
        guard let items = FIFinderSyncController.default().selectedItemURLs() else { return }
        let dirs = items.filter { (try? $0.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory == true }
        guard let dir = dirs.first else { return }

        let ghosttyURL = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.mitchellh.ghostty")
            ?? URL(fileURLWithPath: "/Applications/Ghostty.app")

        let config = NSWorkspace.OpenConfiguration()
        config.arguments = ["--working-directory=\(dir.path)"]
        config.createsNewApplicationInstance = true

        NSWorkspace.shared.openApplication(at: ghosttyURL, configuration: config)
    }

    @objc func openSelectedInCode(_ sender: NSMenuItem) {
        guard let items = FIFinderSyncController.default().selectedItemURLs() else { return }
        let dirs = items.filter { (try? $0.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory == true }

        let codeURL = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.microsoft.VSCode")
            ?? URL(fileURLWithPath: "/Applications/Visual Studio Code.app")

        let config = NSWorkspace.OpenConfiguration()
        config.arguments = dirs.map { $0.path }

        NSWorkspace.shared.openApplication(at: codeURL, configuration: config)
    }

    @objc func newTextFile(_ sender: NSMenuItem) {
        guard let target = FIFinderSyncController.default().targetedURL() else { return }

        let fileManager = FileManager.default
        var fileName = "Untitled.txt"
        var filePath = target.appendingPathComponent(fileName)
        var counter = 2

        while fileManager.fileExists(atPath: filePath.path) {
            fileName = "Untitled \(counter).txt"
            filePath = target.appendingPathComponent(fileName)
            counter += 1
        }

        fileManager.createFile(atPath: filePath.path, contents: Data(), attributes: nil)
    }
}
