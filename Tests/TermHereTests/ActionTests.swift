import AppKit
import Testing
import TermHereKit
@testable import TermHere

@MainActor
@Test func finderResponseUsesSharedFolderRules() throws {
    let script = try #require(NSAppleScript(source: FinderLocationService.source))
    var error: NSDictionary?
    #expect(script.compileAndReturnError(&error))
    func resolve(_ selected: String, _ window: String) throws -> URL {
        let result = NSAppleEventDescriptor.list()
        result.insert(NSAppleEventDescriptor(string: selected), at: 1)
        result.insert(NSAppleEventDescriptor(string: window), at: 2)
        return try FinderLocationService.directoryURL(from: result)
    }
    #expect(try resolve("/Users/Folder ", "/Users").lastPathComponent == "Folder ")
    #expect(try resolve("", "/Users").path == "/Users")
    #expect(try resolve("", "") == FileManager.default.homeDirectoryForCurrentUser.standardizedFileURL)
    #expect(throws: FinderLocationError.self) {
        try FinderLocationService.directoryURL(from: .list())
    }
}

@MainActor
@Test func commandReportsCompletionFailureAndOngoingLaunch() async throws {
    let launcher = TerminalLauncher()
    func run(_ path: String, _ args: [String] = []) async throws -> String {
        try await launcher.execute(.runExecutable(
            executableURL: URL(fileURLWithPath: path),
            arguments: args, workingDirectoryURL: URL(fileURLWithPath: "/Users")
        ))
    }
    do {
        _ = try await run("/usr/bin/false")
        Issue.record("Expected nonzero exit")
    } catch TerminalLauncherError.commandFailed(1) {}
    #expect(try await run("/usr/bin/true") == "Command completed for Users")
    #expect(try await run("/bin/sleep", ["1"]) == "Command started for Users")
}

@MainActor
@Test func toolbarRecoversFromFailuresAndUsesDraftForRetry() async throws {
    let suite = UUID().uuidString
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let settings = PreferencesStore(defaults: defaults)
    settings.terminalID = .customCommand
    settings.customExecutablePath = "/usr/bin/false"
    settings.customArgumentsText = "{path}"
    var denied = true
    let coordinator = AppCoordinator(preferences: settings) {
        if denied { throw FinderLocationError.finderDenied }
        return URL(fileURLWithPath: "/Users")
    }
    #expect(await coordinator.runFinderAction() == false)
    #expect(coordinator.status == .failure(FinderLocationError.finderDenied.localizedDescription))
    denied = false
    #expect(await coordinator.runFinderAction() == false)
    #expect(coordinator.status == .failure(TerminalLauncherError.commandFailed(1).localizedDescription))
    settings.customExecutablePath = "/usr/bin/true"
    #expect(await coordinator.runFinderAction())
    #expect(coordinator.status == .success("Command completed for Users"))
    #expect(defaults.object(forKey: "customExecutablePath") == nil)
}
