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

    @Published var terminalID: TerminalID
    @Published var customApplicationPath: String
    @Published var customExecutablePath: String
    @Published var customArgumentsText: String
    @Published var warpOpensNewWindow: Bool
    @Published private(set) var setupComplete: Bool
    private let applicationURL: @MainActor (TerminalID) -> URL?

    init(
        defaults: UserDefaults = .standard,
        applicationURL: @escaping @MainActor (TerminalID) -> URL? = { TerminalCatalog.applicationURL(for: $0) }
    ) {
        self.applicationURL = applicationURL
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

    // The settings window edits this in-memory draft. Test now uses it directly.
    var isConfigurationReady: Bool {
        (try? launchPlan(directoryURL: FileManager.default.homeDirectoryForCurrentUser)) != nil
    }

    func save() throws {
        _ = try launchPlan(directoryURL: FileManager.default.homeDirectoryForCurrentUser)
        defaults.set(customApplicationPath, forKey: Key.customApplicationPath)
        defaults.set(customExecutablePath, forKey: Key.customExecutablePath)
        defaults.set(customArgumentsText, forKey: Key.customArgumentsText)
        defaults.set(warpOpensNewWindow, forKey: Key.warpOpensNewWindow)
        defaults.set(terminalID.rawValue, forKey: Key.terminalID)
        defaults.set(true, forKey: Key.setupComplete)
        setupComplete = true
    }

    func launchPlan(directoryURL: URL) throws -> TerminalLaunchPlan {
        switch terminalID {
        case .warp:
            guard applicationURL(.warp) != nil else {
                throw TerminalLauncherError.applicationNotInstalled("Warp")
            }
            return try TerminalLaunchPlanner.warp(
                directoryURL: directoryURL,
                opensNewWindow: warpOpensNewWindow
            )

        case .appleTerminal, .iTerm2, .ghostty:
            guard let applicationURL = applicationURL(terminalID) else {
                let name: String = switch terminalID {
                case .appleTerminal: "Terminal"
                case .iTerm2: "iTerm2"
                case .ghostty: "Ghostty"
                default: "The selected terminal"
                }
                throw TerminalLauncherError.applicationNotInstalled(name)
            }
            return TerminalLaunchPlanner.application(
                applicationURL: applicationURL,
                directoryURL: directoryURL
            )

        case .customApplication:
            guard !customApplicationPath.isEmpty else {
                throw TerminalLauncherError.customApplicationMissing
            }
            let applicationURL = URL(fileURLWithPath: customApplicationPath)
            guard FileManager.default.fileExists(atPath: applicationURL.path) else {
                throw TerminalLauncherError.customApplicationUnavailable
            }
            return TerminalLaunchPlanner.application(
                applicationURL: applicationURL,
                directoryURL: directoryURL
            )

        case .customCommand:
            let executableURL: URL?
            if customExecutablePath.isEmpty {
                executableURL = nil
            } else {
                guard FileManager.default.isExecutableFile(
                    atPath: customExecutablePath
                ) else {
                    throw TerminalLauncherError.customExecutableNotRunnable
                }
                executableURL = URL(fileURLWithPath: customExecutablePath)
            }
            return try TerminalLaunchPlanner.customCommand(
                executableURL: executableURL,
                argumentTemplates: customArgumentTemplates,
                directoryURL: directoryURL
            )
        }
    }
}
