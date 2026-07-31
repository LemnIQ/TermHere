import AppKit
import Foundation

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
    func currentDirectoryURL() throws -> URL {
        let source = """
        tell application "Finder"
            set selectedItems to selection
            if (count of selectedItems) > 0 then
                set selectedItem to item 1 of selectedItems
                if class of selectedItem is folder then
                    return POSIX path of (selectedItem as alias)
                else
                    return POSIX path of (container of selectedItem as alias)
                end if
            end if

            if (count of Finder windows) > 0 then
                return POSIX path of (target of front Finder window as alias)
            end if
        end tell

        return ""
        """

        guard let script = NSAppleScript(source: source) else {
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

        let path = descriptor.stringValue?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if path.isEmpty {
            return FileManager.default.homeDirectoryForCurrentUser
        }

        return URL(fileURLWithPath: path, isDirectory: true).standardizedFileURL
    }
}
