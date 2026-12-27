import AppKit
import Testing
@testable import TermHere

@MainActor
private func fixture(_ test: (FinderButtonInstaller, UserDefaults) throws -> Void) throws {
    let domain = "com.jakerains.TermHere.test." + UUID().uuidString
    let home = FileManager.default.temporaryDirectory.appendingPathComponent(domain, isDirectory: true)
    let defaults = UserDefaults(suiteName: domain)!
    defer {
        defaults.removePersistentDomain(forName: domain)
        try? FileManager.default.removeItem(at: home)
    }
    let app = home.appendingPathComponent("Applications/TermHere.app", isDirectory: true)
    let installer = FinderButtonInstaller(app: app, home: home, domain: domain)
    try FileManager.default.createDirectory(at: installer.artwork.deletingLastPathComponent(),
                                             withIntermediateDirectories: true)
    let image = NSImage(size: NSSize(width: 32, height: 32), flipped: false) { rect in
        NSColor.blue.setFill()
        rect.fill()
        return true
    }
    try #require(image.tiffRepresentation).write(to: installer.artwork)
    try test(installer, defaults)
}

private let key = "NSToolbar Configuration Browser"
private let ids = "TB Item Identifiers"
private let items = "TB Item Plists"

@Test @MainActor func installRepairAndRemoveRoundTrip() throws {
    try fixture { installer, defaults in
        let original: [String: Any] = [ids: ["back", "com.apple.finder.SRCH"],
                                       items: ["1": ["other": "preserved"]], "extra": 8]
        defaults.set(original, forKey: key)
        try installer.update(remove: false)
        #expect(installer.aliasWorks)
        #expect(try installer.toolbar().hasSingleAlias)
        let first = try installer.layout()
        #expect(first[ids] as? [String] == ["back", FinderToolbar.location, "com.apple.finder.SRCH"])
        #expect((first[items] as? [String: [String: Any]])?["2"]?["other"] as? String == "preserved")
        let files = try FileManager.default.contentsOfDirectory(at: installer.backups, includingPropertiesForKeys: nil)
        let backup = try #require(files.first)
        let saved = try PropertyListSerialization.propertyList(from: Data(contentsOf: backup), format: nil)
        #expect((saved as? NSDictionary)?.isEqual(to: original) == true)
        try installer.update(remove: false)
        #expect(try installer.toolbar().hasSingleAlias)
        try FileManager.default.removeItem(at: installer.alias)
        try installer.update(remove: false)
        #expect(installer.aliasWorks)
        #expect(try installer.toolbar().hasSingleAlias)
        try installer.update(remove: true)
        try installer.update(remove: true)
        #expect(try (installer.layout() as NSDictionary).isEqual(to: original))
        #expect(installer.aliasWorks)
    }
}

@Test @MainActor func migrationPreservesOtherShortcutsAndAliasPosition() throws {
    try fixture { installer, defaults in
        try installer.prepareAlias()
        let empty = try FinderToolbar([ids: ["back"]], app: installer.app, alias: installer.alias)
        func record(_ url: URL) throws -> [String: Any] {
            let layout = try empty.replacingButtons(with: url)
            return try #require((layout[items] as? [String: [String: Any]])?["1"])
        }
        let other = try record(installer.artwork)
        let alias = try record(installer.alias)
        let loc = FinderToolbar.location
        defaults.set([ids: ["back", loc, "share", loc, loc, FinderToolbar.oldMenu, loc],
                      items: ["1": try record(installer.app), "3": alias, "4": other, "6": alias]], forKey: key)
        try installer.update(remove: false)
        let result = try installer.layout()
        #expect(result[ids] as? [String] == ["back", "share", loc, loc])
        #expect(((result[items] as? [String: NSDictionary])?["3"])?.isEqual(to: other) == true)
        #expect(try installer.toolbar().hasSingleAlias)
    }
}

@Test @MainActor func manualFallbackLeavesUnsupportedPreferencesAlone() throws {
    try fixture { installer, defaults in
        for original in [[ids: [FinderToolbar.location]], ["unknown": ["newFormat"]]] {
            defaults.set(original, forKey: key)
            #expect(throws: ToolbarError.self) { try installer.update(remove: false) }
            #expect(try (installer.layout() as NSDictionary).isEqual(to: original))
        }
        try installer.prepareAlias()
        #expect(installer.aliasWorks)
    }
}

@Test @MainActor func existingFileIsNeverOverwritten() throws {
    try fixture { installer, _ in
        let data = Data("keep me".utf8)
        try data.write(to: installer.alias)
        #expect(throws: ToolbarError.occupied) { try installer.prepareAlias() }
        #expect(try Data(contentsOf: installer.alias) == data)
    }
}
