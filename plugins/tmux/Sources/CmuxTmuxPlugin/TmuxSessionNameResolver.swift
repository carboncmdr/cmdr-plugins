public import Foundation

/// Builds stable tmux session names from persisted workspace/surface ids.
public struct TmuxSessionNameResolver: Sendable {
    /// User-configured prefix substituted for `{prefix}`.
    public let prefix: String
    /// Session-name template with `{prefix}`, `{workspace}`, `{surface}` and `{tab}` placeholders.
    public let template: String

    /// Creates a resolver.
    public init(prefix: String, template: String) {
        self.prefix = prefix
        self.template = template
    }

    /// Resolves the session name for one terminal surface.
    ///
    /// The name is derived only from stable ids and settings so a restored
    /// surface resolves to the same tmux session. Characters tmux rejects
    /// (whitespace, `.`, `:`, etc.) are normalized to `-`.
    public func sessionName(
        workspaceId: UUID,
        surfaceId: UUID,
        maxLength: Int = 64
    ) -> String {
        let workspaceToken = Self.shortID(workspaceId)
        let surfaceToken = Self.shortID(surfaceId)
        let cleanedPrefix = Self.sanitize(prefix)
        let effectivePrefix = cleanedPrefix.isEmpty ? "cmdr" : cleanedPrefix
        let effectiveTemplate = template.isEmpty
            ? "{prefix}-{workspace}-{surface}"
            : template
        var resolved = effectiveTemplate
            .replacingOccurrences(of: "{prefix}", with: effectivePrefix)
            .replacingOccurrences(of: "{workspace}", with: workspaceToken)
            .replacingOccurrences(of: "{surface}", with: surfaceToken)
            .replacingOccurrences(of: "{tab}", with: surfaceToken)
        resolved = Self.sanitize(resolved)
        if resolved.isEmpty {
            resolved = "cmdr-\(surfaceToken)"
        }
        if resolved.count > maxLength {
            resolved = String(resolved.prefix(maxLength))
        }
        return resolved
    }

    private static func shortID(_ id: UUID) -> String {
        let compact = id.uuidString.replacingOccurrences(of: "-", with: "")
        return String(compact.prefix(8)).lowercased()
    }

    private static func sanitize(_ value: String) -> String {
        var result = ""
        let allowed = CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_-")
        for scalar in value.unicodeScalars {
            if allowed.contains(scalar) {
                result.append(Character(scalar))
            } else {
                result.append("-")
            }
        }
        while result.contains("--") {
            result = result.replacingOccurrences(of: "--", with: "-")
        }
        return result.trimmingCharacters(in: CharacterSet(charactersIn: "-"))
    }
}
