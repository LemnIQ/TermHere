import Foundation
import OSLog

@MainActor
final class AppCoordinator: ObservableObject {
    @Published private(set) var status: ActionStatus = .idle

    private let preferences: PreferencesStore
    private let currentDirectory: () throws -> URL
    private let terminalLauncher = TerminalLauncher()
    private let logger = Logger(subsystem: "com.jakerains.TermHere", category: "action")

    init(
        preferences: PreferencesStore,
        currentDirectory: @escaping () throws -> URL = FinderLocationService().currentDirectoryURL
    ) {
        self.currentDirectory = currentDirectory
        self.preferences = preferences
    }

    func runFinderAction() async -> Bool {
        status = .running

        do {
            let directoryURL = try currentDirectory()
            logger.info("Opening terminal for \(directoryURL.path, privacy: .private)")
            let plan = try preferences.launchPlan(directoryURL: directoryURL)
            let message = try await terminalLauncher.execute(plan)
            status = .success(message)
            return true
        } catch {
            logger.error("Finder action failed: \(error.localizedDescription, privacy: .private)")
            status = .failure(error.localizedDescription)
            return false
        }
    }

    func resetStatus() {
        status = .idle
    }
}
