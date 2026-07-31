import AppKit
import TermHereKit

struct TerminalOption: Identifiable {
    enum Presentation {
        case application(URL)
        case customApplication
        case customCommand
    }

    let id: TerminalID
    let name: String
    let detail: String
    let presentation: Presentation

    var icon: NSImage? {
        switch presentation {
        case let .application(url):
            NSWorkspace.shared.icon(forFile: url.path)
        case .customApplication, .customCommand:
            nil
        }
    }
}
