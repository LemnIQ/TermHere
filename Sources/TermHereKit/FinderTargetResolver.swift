import Foundation

public enum FinderTargetResolver {
    public static func directoryURL(
        selectedItemURL: URL?,
        currentFolderURL: URL?,
        fallbackURL: URL,
        fileManager: FileManager = .default
    ) -> URL {
        if let selectedItemURL {
            var isDirectory: ObjCBool = false
            if fileManager.fileExists(atPath: selectedItemURL.path, isDirectory: &isDirectory) {
                return isDirectory.boolValue
                    ? selectedItemURL.standardizedFileURL
                    : selectedItemURL.deletingLastPathComponent().standardizedFileURL
            }
        }

        if let currentFolderURL {
            return currentFolderURL.standardizedFileURL
        }

        return fallbackURL.standardizedFileURL
    }
}
