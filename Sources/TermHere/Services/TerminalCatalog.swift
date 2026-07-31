import AppKit
import TermHereKit

@MainActor
enum TerminalCatalog {
    static func availableOptions() -> [TerminalOption] {
        var options: [TerminalOption] = []

        appendInstalled(
            to: &options,
            id: .appleTerminal,
            name: "Terminal",
            detail: "Built into macOS",
            bundleIdentifiers: ["com.apple.Terminal"]
        )
        appendInstalled(
            to: &options,
            id: .warp,
            name: "Warp",
            detail: "New tab or window",
            bundleIdentifiers: ["dev.warp.Warp-Stable", "dev.warp.Warp-Preview"]
        )
        appendInstalled(
            to: &options,
            id: .iTerm2,
            name: "iTerm2",
            detail: "Open folders with iTerm2",
            bundleIdentifiers: ["com.googlecode.iterm2"]
        )
        appendInstalled(
            to: &options,
            id: .ghostty,
            name: "Ghostty",
            detail: "Open folders with Ghostty",
            bundleIdentifiers: ["com.mitchellh.ghostty"]
        )

        options.append(
            TerminalOption(
                id: .customApplication,
                name: "Other terminal app",
                detail: "Choose an app",
                presentation: .customApplication
            )
        )
        options.append(
            TerminalOption(
                id: .customCommand,
                name: "Custom command",
                detail: "CLI + {path}",
                presentation: .customCommand
            )
        )

        return options
    }

    static func applicationURL(for terminalID: TerminalID) -> URL? {
        switch terminalID {
        case .appleTerminal:
            applicationURL(bundleIdentifiers: ["com.apple.Terminal"])
        case .warp:
            applicationURL(bundleIdentifiers: ["dev.warp.Warp-Stable", "dev.warp.Warp-Preview"])
        case .iTerm2:
            applicationURL(bundleIdentifiers: ["com.googlecode.iterm2"])
        case .ghostty:
            applicationURL(bundleIdentifiers: ["com.mitchellh.ghostty"])
        case .customApplication, .customCommand:
            nil
        }
    }

    private static func appendInstalled(
        to options: inout [TerminalOption],
        id: TerminalID,
        name: String,
        detail: String,
        bundleIdentifiers: [String]
    ) {
        guard let applicationURL = applicationURL(bundleIdentifiers: bundleIdentifiers) else {
            return
        }

        options.append(
            TerminalOption(
                id: id,
                name: name,
                detail: detail,
                presentation: .application(applicationURL)
            )
        )
    }

    private static func applicationURL(bundleIdentifiers: [String]) -> URL? {
        bundleIdentifiers.lazy.compactMap {
            NSWorkspace.shared.urlForApplication(withBundleIdentifier: $0)
        }.first
    }
}
