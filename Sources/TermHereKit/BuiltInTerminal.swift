import Foundation

public enum TerminalID: String, CaseIterable, Codable, Sendable {
    case appleTerminal
    case warp
    case iTerm2
    case ghostty
    case customApplication
    case customCommand
}

public struct BuiltInTerminal: Sendable {
    public let id: TerminalID
    public let name: String
    public let detail: String
    public let bundleIdentifiers: [String]

    public static let all: [BuiltInTerminal] = [
        .init(id: .appleTerminal, name: "Terminal", detail: "Built into macOS",
              bundleIdentifiers: ["com.apple.Terminal"]),
        .init(id: .warp, name: "Warp", detail: "New tab or window",
              bundleIdentifiers: ["dev.warp.Warp-Stable", "dev.warp.Warp-Preview"]),
        .init(id: .iTerm2, name: "iTerm2", detail: "Open folders with iTerm2",
              bundleIdentifiers: ["com.googlecode.iterm2"]),
        .init(id: .ghostty, name: "Ghostty", detail: "Open folders with Ghostty",
              bundleIdentifiers: ["com.mitchellh.ghostty"])
    ]

    public func locate(using lookup: (String) -> URL?) -> URL? {
        for identifier in bundleIdentifiers {
            if let url = lookup(identifier) { return url }
        }
        return nil
    }
}
