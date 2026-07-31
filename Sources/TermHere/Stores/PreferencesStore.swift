import Foundation
import TermHereKit

@MainActor
final class PreferencesStore: ObservableObject {
    private enum Key {
        static let terminalID = "terminalID"
        static let customApplicationPath = "customApplicationPath"
        static let customExecutablePath = "customExecutablePath"
        static let customArgumentsText = "customArgumentsText"
        static let warpOpensNewWindow = "warpOpensNewWindow"
        static let setupComplete = "setupComplete"
    }

    private let defaults: UserDefaults

    @Published var terminalID: TerminalID {
        didSet { defaults.set(terminalID.rawValue, forKey: Key.terminalID) }
    }

    @Published var customApplicationPath: String {
        didSet { defaults.set(customApplicationPath, forKey: Key.customApplicationPath) }
    }

    @Published var customExecutablePath: String {
        didSet { defaults.set(customExecutablePath, forKey: Key.customExecutablePath) }
    }

    @Published var customArgumentsText: String {
        didSet { defaults.set(customArgumentsText, forKey: Key.customArgumentsText) }
    }

    @Published var warpOpensNewWindow: Bool {
        didSet { defaults.set(warpOpensNewWindow, forKey: Key.warpOpensNewWindow) }
    }

    @Published var setupComplete: Bool {
        didSet { defaults.set(setupComplete, forKey: Key.setupComplete) }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        let storedTerminalID = defaults.string(forKey: Key.terminalID)
            .flatMap(TerminalID.init(rawValue:))

        terminalID = storedTerminalID ?? .appleTerminal
        customApplicationPath = defaults.string(forKey: Key.customApplicationPath) ?? ""
        customExecutablePath = defaults.string(forKey: Key.customExecutablePath) ?? ""
        customArgumentsText = defaults.string(forKey: Key.customArgumentsText)
            ?? "--working-directory\n{path}"
        warpOpensNewWindow = defaults.object(forKey: Key.warpOpensNewWindow) as? Bool ?? false
        setupComplete = defaults.bool(forKey: Key.setupComplete)
    }

    var customArgumentTemplates: [String] {
        customArgumentsText
            .split(whereSeparator: \.isNewline)
            .map(String.init)
            .filter { !$0.isEmpty }
    }

    var isConfigurationReady: Bool {
        switch terminalID {
        case .appleTerminal, .warp, .iTerm2, .ghostty:
            true
        case .customApplication:
            !customApplicationPath.isEmpty
                && FileManager.default.fileExists(atPath: customApplicationPath)
        case .customCommand:
            !customExecutablePath.isEmpty
                && FileManager.default.isExecutableFile(atPath: customExecutablePath)
                && customArgumentTemplates.contains(where: { $0.contains("{path}") })
        }
    }
}
