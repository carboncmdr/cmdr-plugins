public import Foundation

/// Mirror of the Cmdr core plugin contract (`host.apiVersion` 1.0).
///
/// Source of truth: `carboncmdr/cmdr`,
/// `Packages/macOS/CmuxFoundation/Sources/CmuxFoundation/Plugin/`.
/// Keep the shapes here in sync when the host API version bumps.
public struct CmuxPluginManifest: Codable, Equatable, Sendable {
    /// Stable reverse-DNS identifier.
    public let id: String
    /// Human-readable plugin name.
    public let displayName: String
    /// Plugin version string.
    public let version: String
    /// Capability identifiers the plugin registers (for diagnostics).
    public let capabilities: [String]

    /// Creates a plugin manifest.
    public init(
        id: String,
        displayName: String,
        version: String,
        capabilities: [String] = []
    ) {
        self.id = id
        self.displayName = displayName
        self.version = version
        self.capabilities = capabilities
    }
}

/// Lifecycle contract for an in-process Cmdr plugin.
public protocol CmuxPlugin: AnyObject, Sendable {
    /// Manifest declared by the plugin.
    var manifest: CmuxPluginManifest { get }

    /// Called once when the plugin is registered/activated by the host.
    func activate()

    /// Called when the plugin is unregistered or the host shuts down.
    func deactivate()
}

public extension CmuxPlugin {
    func activate() {}
    func deactivate() {}
}

/// Stable identity of one terminal surface spawn, supplied by the host.
public struct CmuxTerminalSpawnContext: Sendable, Equatable {
    /// Persisted workspace (container) identifier.
    public let workspaceId: UUID
    /// Persisted terminal surface (panel) identifier.
    public let surfaceId: UUID
    /// Whether this spawn restores a surface that previously existed.
    public let isRestore: Bool
    /// Whether the host already has an explicit launch command.
    public let hasExplicitCommand: Bool
    /// Whether the surface is backed by a remote PTY/transport.
    public let isRemoteTerminal: Bool

    /// Creates a spawn context.
    public init(
        workspaceId: UUID,
        surfaceId: UUID,
        isRestore: Bool,
        hasExplicitCommand: Bool,
        isRemoteTerminal: Bool
    ) {
        self.workspaceId = workspaceId
        self.surfaceId = surfaceId
        self.isRestore = isRestore
        self.hasExplicitCommand = hasExplicitCommand
        self.isRemoteTerminal = isRemoteTerminal
    }
}

/// Plugin hook that may wrap the launch command of a plain terminal shell.
public protocol CmuxTerminalCommandProvider: AnyObject, Sendable {
    /// Stable identifier used to unregister the provider.
    var providerID: String { get }

    /// Returns a replacement launch command, or `nil` to pass through.
    func wrapTerminalCommand(
        cwd: String?,
        command: String,
        context: CmuxTerminalSpawnContext
    ) -> String?
}
