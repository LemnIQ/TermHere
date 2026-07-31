import Foundation

public enum TerminalID: String, CaseIterable, Codable, Sendable {
    case appleTerminal
    case warp
    case iTerm2
    case ghostty
    case customApplication
    case customCommand
}

public enum TerminalLaunchPlan: Equatable, Sendable {
    case openURL(URL)
    case openApplication(applicationURL: URL, directoryURL: URL)
    case runExecutable(executableURL: URL, arguments: [String], workingDirectoryURL: URL)
}

public enum TerminalLaunchPlanError: LocalizedError, Equatable {
    case invalidWarpURL
    case missingExecutable
    case missingPathPlaceholder

    public var errorDescription: String? {
        switch self {
        case .invalidWarpURL:
            "TermHere could not create a valid Warp URL."
        case .missingExecutable:
            "Choose the terminal command TermHere should run."
        case .missingPathPlaceholder:
            "Add {path} to one of the arguments so TermHere knows where the folder belongs."
        }
    }
}

public enum TerminalLaunchPlanner {
    public static func warp(directoryURL: URL, opensNewWindow: Bool) throws -> TerminalLaunchPlan {
        var components = URLComponents()
        components.scheme = "warp"
        components.host = "action"
        components.path = opensNewWindow ? "/new_window" : "/new_tab"
        components.queryItems = [
            URLQueryItem(name: "path", value: directoryURL.path)
        ]

        guard let url = components.url else {
            throw TerminalLaunchPlanError.invalidWarpURL
        }

        return .openURL(url)
    }

    public static func application(
        applicationURL: URL,
        directoryURL: URL
    ) -> TerminalLaunchPlan {
        .openApplication(applicationURL: applicationURL, directoryURL: directoryURL)
    }

    public static func customCommand(
        executableURL: URL?,
        argumentTemplates: [String],
        directoryURL: URL
    ) throws -> TerminalLaunchPlan {
        guard let executableURL else {
            throw TerminalLaunchPlanError.missingExecutable
        }

        guard argumentTemplates.contains(where: { $0.contains("{path}") }) else {
            throw TerminalLaunchPlanError.missingPathPlaceholder
        }

        let arguments = argumentTemplates.map {
            $0.replacingOccurrences(of: "{path}", with: directoryURL.path)
        }

        return .runExecutable(
            executableURL: executableURL,
            arguments: arguments,
            workingDirectoryURL: directoryURL
        )
    }
}
