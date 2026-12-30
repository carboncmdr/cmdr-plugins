import XCTest
@testable import CmuxPluginAPI
@testable import CmuxTmuxPlugin

final class TmuxPluginTests: XCTestCase {
    private let workspaceId = UUID(uuidString: "11111111-2222-3333-4444-555555555555")!
    private let surfaceId = UUID(uuidString: "66666666-7777-8888-9999-aaaaaaaaaaaa")!

    private func context(
        surfaceId: UUID? = nil,
        isRestore: Bool = false,
        hasExplicitCommand: Bool = false,
        isRemoteTerminal: Bool = false
    ) -> CmuxTerminalSpawnContext {
        CmuxTerminalSpawnContext(
            workspaceId: workspaceId,
            surfaceId: surfaceId ?? self.surfaceId,
            isRestore: isRestore,
            hasExplicitCommand: hasExplicitCommand,
            isRemoteTerminal: isRemoteTerminal
        )
    }

    func testDisabledByDefaultLeavesCommandUntouched() {
        let plugin = TmuxTerminalPlugin(settings: TmuxSettings())

        XCTAssertNil(plugin.wrapTerminalCommand(cwd: "/tmp", command: "/bin/zsh", context: context()))
        XCTAssertFalse(TmuxSettings().enabled)
    }

    func testPlainSpawnCreatesOrAttachesStableSession() throws {
        let plugin = TmuxTerminalPlugin(settings: TmuxSettings(enabled: true))
        let wrapped = try XCTUnwrap(
            plugin.wrapTerminalCommand(cwd: "/Users/me/project", command: "/bin/zsh", context: context())
        )

        XCTAssertTrue(wrapped.hasPrefix("/usr/bin/env /bin/sh -c '"))
        XCTAssertTrue(wrapped.contains("tmux new-session -A -s"))
        XCTAssertTrue(wrapped.contains("cmdr-"))
        XCTAssertTrue(wrapped.contains("/Users/me/project"))
        XCTAssertTrue(wrapped.contains("command -v tmux"))
        XCTAssertTrue(wrapped.contains("exec /bin/zsh"))
        // Session name is derived from persisted ids, so it is stable per surface.
        XCTAssertEqual(
            plugin.wrapTerminalCommand(cwd: "/Users/me/project", command: "/bin/zsh", context: context()),
            wrapped
        )
    }

    func testDifferentTabsGetDifferentSessionNames() throws {
        let plugin = TmuxTerminalPlugin(settings: TmuxSettings(enabled: true))
        let other = UUID(uuidString: "bbbbbbbb-cccc-dddd-eeee-ffffffffffff")!
        let first = try XCTUnwrap(plugin.wrapTerminalCommand(cwd: nil, command: "/bin/zsh", context: context()))
        let second = try XCTUnwrap(
            plugin.wrapTerminalCommand(cwd: nil, command: "/bin/zsh", context: context(surfaceId: other))
        )
        XCTAssertNotEqual(first, second)
    }

    func testRestoreAttachesOnlyWhenExistingSessionIsPresent() throws {
        let plugin = TmuxTerminalPlugin(settings: TmuxSettings(enabled: true))
        let wrapped = try XCTUnwrap(
            plugin.wrapTerminalCommand(cwd: "/tmp", command: "/bin/zsh", context: context(isRestore: true))
        )

        XCTAssertTrue(wrapped.contains("tmux has-session -t"))
        XCTAssertTrue(wrapped.contains("exec tmux attach-session -t"))
        XCTAssertTrue(wrapped.contains("cmdr-"))
        XCTAssertFalse(wrapped.contains("new-session"))
        XCTAssertTrue(wrapped.contains("exec /bin/zsh"))
    }

    func testExplicitCommandsAndRemoteTerminalsAreLeftAlone() {
        let plugin = TmuxTerminalPlugin(settings: TmuxSettings(enabled: true))
        XCTAssertNil(
            plugin.wrapTerminalCommand(cwd: nil, command: "pi --resume", context: context(hasExplicitCommand: true))
        )
        XCTAssertNil(
            plugin.wrapTerminalCommand(cwd: nil, command: "/bin/zsh", context: context(isRemoteTerminal: true))
        )
        XCTAssertNil(plugin.wrapTerminalCommand(cwd: nil, command: "   ", context: context()))
    }

    func testSessionNameResolverSanitizesAndHonoursTemplate() {
        let resolver = TmuxSessionNameResolver(prefix: "my cmdr.v2", template: "{prefix}:{workspace}-{surface}")
        let name = resolver.sessionName(workspaceId: workspaceId, surfaceId: surfaceId)

        XCTAssertEqual(name, "my-cmdr-v2-11111111-66666666")
        XCTAssertFalse(name.contains(" "))
        XCTAssertFalse(name.contains(":"))

        let custom = TmuxSessionNameResolver(prefix: "", template: "{tab}")
        XCTAssertEqual(
            custom.sessionName(workspaceId: workspaceId, surfaceId: surfaceId),
            "66666666"
        )
    }
}
