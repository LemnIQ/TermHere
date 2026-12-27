import AppKit
import FinderAlias

enum ToolbarError: LocalizedError {
    case unsupported, changed, writeFailed, occupied, aliasFailed, restartFailed, moveApp

    var errorDescription: String? {
        switch self {
        case .unsupported: "Finder’s toolbar layout is unavailable or unfamiliar. Use manual setup."
        case .changed: "The toolbar changed during setup. Try again."
        case .writeFailed: "Couldn’t verify the toolbar change. Check Finder or use manual setup."
        case .occupied: "A different item named TermHere Glass already exists in your Applications folder. Move it first."
        case .aliasFailed: "Couldn’t create the round shortcut. You can drag the app itself instead."
        case .restartFailed: "The layout was saved. Relaunch Finder to refresh the toolbar."
        case .moveApp: "Move TermHere to Applications and open it from there before adding the button."
        }
    }
}

struct FinderToolbar {
    typealias Layout = [String: Any]
    static let location = "com.apple.finder.loc "
    static let oldMenu = "com.jakerains.TermHere.FinderMenu"
    private let original: Layout
    private let ids: [String]
    private let records: [String: Layout]
    private let aliases: [Int]
    private let owned: Set<Int>

    var hasButton: Bool { !owned.isEmpty }
    var hasSingleAlias: Bool { aliases.count == 1 && owned.count == 1 }

    init(_ layout: Layout, app: URL, alias: URL) throws {
        guard let ids = layout["TB Item Identifiers"] as? [String], !ids.isEmpty,
              let records = (layout["TB Item Plists"] ?? Layout()) as? [String: Layout],
              records.keys.allSatisfy({ key in
                  guard let i = Int(key) else { return false }
                  return ids.indices.contains(i) && String(i) == key
              }) else { throw ToolbarError.unsupported }

        var aliases = [Int]()
        var owned = Set<Int>()
        let aliasRef = THFileReference(alias)
        let appRef = THFileReference(app)
        for index in ids.indices {
            if ids[index] == Self.oldMenu { owned.insert(index) }
            guard ids[index] == Self.location else { continue }
            guard let record = records[String(index)],
                  let ref = record["_CFURLString"] as? String,
                  let data = record["_CFURLAliasData"] as? Data,
                  let path = THAliasPath(data) else { throw ToolbarError.unsupported }
            if ref == aliasRef || path == alias.path || path == alias.resolvingSymlinksInPath().path {
                aliases.append(index)
                owned.insert(index)
            } else if ref == appRef || path == app.path || path == app.resolvingSymlinksInPath().path {
                owned.insert(index)
            }
        }
        self.original = layout
        self.ids = ids
        self.records = records
        self.aliases = aliases
        self.owned = owned
    }

    // Reindex all item metadata along with its button. Prefer the existing
    // circular alias's slot, then the old app slot, then just before Search.
    func replacingButtons(with alias: URL?) throws -> Layout {
        let slot = aliases.first ?? owned.min() ?? ids.firstIndex(of: "com.apple.finder.SRCH") ?? ids.count
        var newIDs = [String]()
        var newRecords = [String: Layout]()
        for i in 0...ids.count {
            if i == slot, let alias {
                guard let ref = THFileReference(alias),
                      let data = THAliasRecord(alias) else { throw ToolbarError.aliasFailed }
                newRecords[String(newIDs.count)] = [
                    "_CFURLString": ref, "_CFURLStringType": 15, "_CFURLAliasData": data
                ]
                newIDs.append(Self.location)
            }
            if i < ids.count && !owned.contains(i) {
                newRecords[String(newIDs.count)] = records[String(i)]
                newIDs.append(ids[i])
            }
        }
        var result = original
        result["TB Item Identifiers"] = newIDs
        result["TB Item Plists"] = newRecords
        return result
    }
}
