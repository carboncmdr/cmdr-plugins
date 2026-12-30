public import Foundation

/// Settings for the tmux terminal plugin (`tmux.*` keys in `cmux.json`).
public struct TmuxSettings: Sendable, Equatable {
    /// UserDefaults / managed-settings key for the master switch.
    public static let enabledKey = "tmux.enabled"
    /// UserDefaults / managed-settings key for the session-name prefix.
    public static let sessionPrefixKey = "tmux.sessionPrefix"
    /// UserDefaults / managed-settings key for the session-name template.
    public static let sessionTemplateKey = "tmux.sessionTemplate"

    /// Master switch. Defaults off so existing terminal spawning is unchanged.
    public var enabled: Bool
    /// Session-name prefix substituted for `{prefix}` in the template.
    public var sessionPrefix: String
    /// Session-name template. Placeholders: `{prefix}`, `{workspace}`,
    /// `{surface}` (alias `{tab}`).
    public var sessionTemplate: String

    /// Creates settings with explicit values.
    public init(
        enabled: Bool = false,
        sessionPrefix: String = "cmdr",
        sessionTemplate: String = "{prefix}-{workspace}-{surface}"
    ) {
        self.enabled = enabled
        self.sessionPrefix = sessionPrefix
        self.sessionTemplate = sessionTemplate
    }

    /// Reads settings from the host's defaults (managed values live under the
    /// same keys).
    public init(defaults: UserDefaults) {
        if defaults.object(forKey: Self.enabledKey) != nil {
            self.enabled = defaults.bool(forKey: Self.enabledKey)
        } else {
            self.enabled = false
        }
        self.sessionPrefix = defaults.string(forKey: Self.sessionPrefixKey) ?? "cmdr"
        self.sessionTemplate = defaults.string(forKey: Self.sessionTemplateKey)
            ?? "{prefix}-{workspace}-{surface}"
    }
}
