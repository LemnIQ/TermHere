import AppKit
import Foundation
import TermHereKit

enum FinderLocationError: LocalizedError {
    case scriptCreationFailed
    case finderDenied
    case finderFailed(String)

    var errorDescription: String? {
        switch self {
        case .scriptCreationFailed:
            "TermHere could not prepare its Finder request."
        case .finderDenied:
            "Finder access is off. Allow TermHere in System Settings → Privacy & Security → Automation, then try again."
        case let .finderFailed(message):
            "Finder could not provide the current folder. \(message)"
        }
    }
}

struct FinderLocationService {
    static let source = """
        tell application "Finder"
            set selectedItems to selection
            if (count of selectedItems) > 0 then
                set selectedItem to item 1 of selectedItems
                if class of selectedItem is folder then
                    return {POSIX path of (selectedItem as alias), ""}
                else
                    return {POSIX path of (container of selectedItem as alias), ""}
                end if
            end if

            if (count of Finder windows) > 0 then
                return {"", POSIX path of (target of front Finder window as alias)}
            end if
        end tell

        return {"", ""}
        """

    func currentDirectoryURL() throws -> URL {
        guard let script = NSAppleScript(source: Self.source) else {
            throw FinderLocationError.scriptCreationFailed
        }

        var error: NSDictionary?
        let descriptor = script.executeAndReturnError(&error)

        if let error {
            let number = error[NSAppleScript.errorNumber] as? Int
            if number == -1743 || number == -10004 {
                throw FinderLocationError.finderDenied
            }

            let message = error[NSAppleScript.errorMessage] as? String ?? "Unknown Finder error."
            throw FinderLocationError.finderFailed(message)
        }

        return try Self.directoryURL(from: descriptor)
    }

    static func directoryURL(from result: NSAppleEventDescriptor) throws -> URL {
        guard result.numberOfItems == 2,
              let selection = result.atIndex(1)?.stringValue,
              let window = result.atIndex(2)?.stringValue else {
            throw FinderLocationError.finderFailed("Unexpected Finder response.")
        }
        return FinderTargetResolver.directoryURL(
            selectedDirectoryURL: selection.isEmpty ? nil : URL(fileURLWithPath: selection, isDirectory: true),
            currentFolderURL: window.isEmpty ? nil : URL(fileURLWithPath: window, isDirectory: true),
            fallbackURL: FileManager.default.homeDirectoryForCurrentUser
        )
    }
}
