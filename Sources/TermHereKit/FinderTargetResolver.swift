import Foundation

public enum FinderTargetResolver {
    public static func directoryURL(
        selectedItemURL: URL?,
        currentFolderURL: URL?,
        fallbackURL: URL,
        fileManager: FileManager = .default
    ) -> URL {
        var selectedDirectoryURL: URL?
        if let selectedItemURL {
            var isDirectory: ObjCBool = false
            if fileManager.fileExists(atPath: selectedItemURL.path, isDirectory: &isDirectory) {
                selectedDirectoryURL = isDirectory.boolValue
                    ? selectedItemURL
                    : selectedItemURL.deletingLastPathComponent()
            }
        }

        return directoryURL(
            selectedDirectoryURL: selectedDirectoryURL,
            currentFolderURL: currentFolderURL,
            fallbackURL: fallbackURL
        )
    }

    // Finder already knows the containing folder of packages and aliases.
    // Avoid reclassifying those items with a second filesystem lookup.
    public static func directoryURL(
        selectedDirectoryURL: URL?,
        currentFolderURL: URL?,
        fallbackURL: URL
    ) -> URL {
        (selectedDirectoryURL ?? currentFolderURL ?? fallbackURL).standardizedFileURL
    }
}
