import Foundation
import Testing
@testable import TermHereKit

@Test
func warpPlanEncodesTheDirectory() throws {
    let directory = URL(fileURLWithPath: "/Users/Jake/My Project")
    let plan = try TerminalLaunchPlanner.warp(directoryURL: directory, opensNewWindow: false)

    guard case let .openURL(url) = plan else {
        Issue.record("Expected a Warp URL plan")
        return
    }

    #expect(url.scheme == "warp")
    #expect(url.host == "action")
    #expect(url.path == "/new_tab")
    #expect(URLComponents(url: url, resolvingAgainstBaseURL: false)?
        .queryItems?
        .first(where: { $0.name == "path" })?
        .value == directory.path)
}

@Test
func customCommandReplacesPathWithoutUsingAShell() throws {
    let executable = URL(fileURLWithPath: "/opt/homebrew/bin/wezterm")
    let directory = URL(fileURLWithPath: "/Users/Jake/Code")

    let plan = try TerminalLaunchPlanner.customCommand(
        executableURL: executable,
        argumentTemplates: ["start", "--cwd", "{path}"],
        directoryURL: directory
    )

    #expect(
        plan == .runExecutable(
            executableURL: executable,
            arguments: ["start", "--cwd", "/Users/Jake/Code"],
            workingDirectoryURL: directory
        )
    )
}

@Test
func customCommandRequiresAPathPlaceholder() {
    #expect(throws: TerminalLaunchPlanError.missingPathPlaceholder) {
        try TerminalLaunchPlanner.customCommand(
            executableURL: URL(fileURLWithPath: "/usr/bin/open"),
            argumentTemplates: ["-a", "Example"],
            directoryURL: URL(fileURLWithPath: "/tmp/example")
        )
    }
}
