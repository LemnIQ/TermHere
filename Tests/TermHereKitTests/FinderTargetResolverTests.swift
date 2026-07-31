import Foundation
import Testing
@testable import TermHereKit

@Test
func selectedFolderWins() throws {
    let root = FileManager.default.temporaryDirectory
        .appendingPathComponent(UUID().uuidString, isDirectory: true)
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: root) }

    let result = FinderTargetResolver.directoryURL(
        selectedItemURL: root,
        currentFolderURL: URL(fileURLWithPath: "/tmp/current"),
        fallbackURL: URL(fileURLWithPath: "/tmp/fallback")
    )

    #expect(result == root.standardizedFileURL)
}

@Test
func selectedFileUsesItsParentFolder() throws {
    let root = FileManager.default.temporaryDirectory
        .appendingPathComponent(UUID().uuidString, isDirectory: true)
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    let file = root.appendingPathComponent("notes.txt")
    try Data("hello".utf8).write(to: file)
    defer { try? FileManager.default.removeItem(at: root) }

    let result = FinderTargetResolver.directoryURL(
        selectedItemURL: file,
        currentFolderURL: nil,
        fallbackURL: URL(fileURLWithPath: "/tmp/fallback")
    )

    #expect(result == root.standardizedFileURL)
}

@Test
func currentFolderAndFallbackAreUsedInOrder() {
    let current = URL(fileURLWithPath: "/tmp/current")
    let fallback = URL(fileURLWithPath: "/tmp/fallback")

    #expect(
        FinderTargetResolver.directoryURL(
            selectedItemURL: nil,
            currentFolderURL: current,
            fallbackURL: fallback
        ) == current
    )

    #expect(
        FinderTargetResolver.directoryURL(
            selectedItemURL: nil,
            currentFolderURL: nil,
            fallbackURL: fallback
        ) == fallback
    )
}
