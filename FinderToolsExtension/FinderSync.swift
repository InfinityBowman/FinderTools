import Cocoa
import FinderSync

class FinderSync: FIFinderSync {

    override init() {
        super.init()
        FIFinderSyncController.default().directoryURLs = [URL(fileURLWithPath: "/")]
    }

    // MARK: - Context Menu

    override func menu(for menuKind: FIMenuKind) -> NSMenu? {
        guard menuKind == .contextualMenuForContainer else { return nil }

        let menu = NSMenu(title: "FinderTools")

        let ghosttyItem = NSMenuItem(
            title: "Open in Ghostty",
            action: #selector(openGhosttyHere(_:)),
            keyEquivalent: ""
        )
        ghosttyItem.image = appIcon(bundleID: "com.mitchellh.ghostty")
        menu.addItem(ghosttyItem)

        let codeItem = NSMenuItem(
            title: "Open in Code",
            action: #selector(openInCode(_:)),
            keyEquivalent: ""
        )
        codeItem.image = appIcon(bundleID: "com.microsoft.VSCode")
        menu.addItem(codeItem)

        let newFileItem = NSMenuItem(
            title: "New Text File",
            action: #selector(newTextFile(_:)),
            keyEquivalent: ""
        )
        newFileItem.image = makeMenuImage(systemName: "doc.badge.plus")
        menu.addItem(newFileItem)

        return menu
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
