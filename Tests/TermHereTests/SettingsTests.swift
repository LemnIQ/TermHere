import Foundation
import Testing
import TermHereKit
@testable import TermHere

@MainActor
@Test func closingWithoutSavingPreservesWorkingSettings() throws {
    let suite = UUID().uuidString
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let folder = URL(fileURLWithPath: "/tmp")
    let draft = PreferencesStore(defaults: defaults) { _ in folder }
    draft.terminalID = .warp
    draft.warpOpensNewWindow = true
    try draft.save()
    draft.terminalID = .customCommand
    draft.warpOpensNewWindow = false
    draft.customArgumentsText = "start\n{path}"
    #expect(throws: TerminalLaunchPlanError.missingExecutable) { try draft.save() }
    draft.customExecutablePath = "/usr/bin/true"
    #expect(try draft.launchPlan(directoryURL: folder) == .runExecutable(
        executableURL: URL(fileURLWithPath: "/usr/bin/true"),
        arguments: ["start", folder.path], workingDirectoryURL: folder
    ))
    let reopened = PreferencesStore(defaults: defaults) { _ in folder }
    #expect(reopened.setupComplete)
    #expect(reopened.terminalID == .warp)
    #expect(reopened.warpOpensNewWindow)
    #expect(reopened.customExecutablePath.isEmpty)
    #expect(reopened.customArgumentsText == "--working-directory\n{path}")
    try draft.save()
    let saved = PreferencesStore(defaults: defaults)
    #expect(try saved.launchPlan(directoryURL: folder) == draft.launchPlan(directoryURL: folder))
}

@MainActor
@Test(arguments: [TerminalID.appleTerminal, .warp, .iTerm2, .ghostty])
func recheckInstallationBeforeSaveAndLaunch(_ id: TerminalID) throws {
    let suite = UUID().uuidString
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let folder = URL(fileURLWithPath: "/tmp")
    var installed = true
    let draft = PreferencesStore(defaults: defaults) { _ in installed ? folder : nil }
    draft.terminalID = id
    #expect(draft.isConfigurationReady)
    _ = try draft.launchPlan(directoryURL: folder)
    installed = false
    #expect(!draft.isConfigurationReady)
    #expect(throws: TerminalLauncherError.self) { try draft.save() }
    #expect(throws: TerminalLauncherError.self) { try draft.launchPlan(directoryURL: folder) }
    #expect(!draft.setupComplete)
}
