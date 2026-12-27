import AppKit
import TermHereKit

@MainActor
enum TerminalCatalog {
    static func availableOptions() -> [TerminalOption] {
        var options = BuiltInTerminal.all.compactMap { terminal -> TerminalOption? in
            guard let url = applicationURL(for: terminal.id) else { return nil }
            return TerminalOption(id: terminal.id, name: terminal.name, detail: terminal.detail,
                                  presentation: .application(url))
        }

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
        BuiltInTerminal.all.first { $0.id == terminalID }?.locate {
            NSWorkspace.shared.urlForApplication(withBundleIdentifier: $0)
        }
    }
}
