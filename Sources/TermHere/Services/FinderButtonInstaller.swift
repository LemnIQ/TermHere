import AppKit

struct FinderButtonInstaller {
    typealias Layout = FinderToolbar.Layout
    private let domain: CFString
    private let key = "NSToolbar Configuration Browser" as CFString
    let app: URL
    let alias: URL
    let backups: URL
    let artwork: URL

    init(app: URL = Bundle.main.bundleURL,
         home: URL = FileManager.default.homeDirectoryForCurrentUser,
         domain: String = "com.apple.finder") {
        self.app = app
        self.domain = domain as CFString
        alias = home.appendingPathComponent("Applications/TermHere Glass")
        backups = home.appendingPathComponent("Library/Application Support/TermHere/Toolbar Backups")
        artwork = app.appendingPathComponent("Contents/Resources/TermHereGlass.icns")
    }

    func layout() throws -> Layout {
        guard CFPreferencesAppSynchronize(domain),
              let value = CFPreferencesCopyAppValue(key, domain) as? Layout else {
            throw ToolbarError.unsupported
        }
        return value
    }

    func toolbar() throws -> FinderToolbar {
        try FinderToolbar(layout(), app: app, alias: alias)
    }

    var aliasWorks: Bool {
        guard let target = try? URL(resolvingAliasFileAt: alias, options: [.withoutUI, .withoutMounting]) else {
            return false
        }
        return target.standardizedFileURL == app.standardizedFileURL
    }

    @MainActor
    func prepareAlias() throws {
        let fm = FileManager.default
        let folder = alias.deletingLastPathComponent()
        guard [folder.path, "/Applications"].contains(app.deletingLastPathComponent().path) else {
            throw ToolbarError.moveApp
        }
        guard let icon = NSImage(contentsOf: artwork) else { throw ToolbarError.aliasFailed }
        try fm.createDirectory(at: folder, withIntermediateDirectories: true)
        if (try? fm.attributesOfItem(atPath: alias.path)) != nil {
            guard (try alias.resourceValues(forKeys: [.isSymbolicLinkKey])).isSymbolicLink != true,
                  aliasWorks else { throw ToolbarError.occupied }
        } else {
            // Publish only a complete alias. Moving refuses to replace a conflicting file.
            let temporary = folder.appendingPathComponent(".TermHere-\(UUID().uuidString)")
            defer { try? fm.removeItem(at: temporary) }
            let bookmark = try app.bookmarkData(options: .suitableForBookmarkFile,
                                                includingResourceValuesForKeys: nil, relativeTo: nil)
            try URL.writeBookmarkData(bookmark, to: temporary)
            try fm.moveItem(at: temporary, to: alias)
        }
        guard aliasWorks, NSWorkspace.shared.setIcon(icon, forFile: alias.path, options: []) else {
            throw ToolbarError.aliasFailed
        }
    }

    @MainActor
    func update(remove: Bool) throws {
        let before = try layout()
        let toolbar = try FinderToolbar(before, app: app, alias: alias)
        if remove && !toolbar.hasButton { return }
        if remove && (try? FileManager.default.attributesOfItem(atPath: alias.path)) != nil && !aliasWorks {
            throw ToolbarError.occupied
        }
        if !remove { try prepareAlias() }
        let after = try toolbar.replacingButtons(with: remove ? nil : alias)
        guard !(before as NSDictionary).isEqual(to: after) else { return }

        try FileManager.default.createDirectory(at: backups, withIntermediateDirectories: true,
                                                attributes: [.posixPermissions: 0o700])
        let backup = backups.appendingPathComponent("Toolbar-\(UUID().uuidString).plist")
        try PropertyListSerialization.data(fromPropertyList: before, format: .binary, options: 0)
            .write(to: backup, options: .atomic)
        guard (try layout() as NSDictionary).isEqual(to: before) else { throw ToolbarError.changed }
        CFPreferencesSetAppValue(key, after as CFDictionary, domain)
        guard (try layout() as NSDictionary).isEqual(to: after) else { throw ToolbarError.writeFailed }
    }

    @MainActor
    func refreshFinder(removing: Bool) async throws {
        let finderID = "com.apple.finder"
        if let finder = NSRunningApplication.runningApplications(withBundleIdentifier: finderID).first {
            guard finder.terminate() else { throw ToolbarError.restartFailed }
            for _ in 0..<50 where !finder.isTerminated {
                try await Task.sleep(for: .milliseconds(100))
            }
            guard finder.isTerminated else { throw ToolbarError.restartFailed }
        }
        if NSRunningApplication.runningApplications(withBundleIdentifier: finderID).isEmpty {
            let config = NSWorkspace.OpenConfiguration()
            config.activates = false
            _ = try await NSWorkspace.shared.openApplication(
                at: URL(fileURLWithPath: "/System/Library/CoreServices/Finder.app"), configuration: config)
        }
        try await Task.sleep(for: .seconds(1))
        let saved = try toolbar()
        guard removing ? !saved.hasButton : (saved.hasSingleAlias && aliasWorks) else {
            throw ToolbarError.writeFailed
        }
    }
}
