import Foundation

/// Builds POSIX shell launchers that start or attach to a tmux session.
public struct TmuxLaunchScriptBuilder: Sendable {
    /// Creates a builder.
    public init() {}

    /// Wraps a shell script as a Ghostty launch command line.
    public func shellCommand(script: String) -> String {
        "/usr/bin/env /bin/sh -c \(Self.singleQuote(script))"
    }

    /// Builds the launcher script body.
    ///
    /// - New terminals (`isRestore == false`): `tmux new-session -A -s <name>`
    ///   creates the session or attaches if it already exists.
    /// - Restored terminals (`isRestore == true`): attach only when
    ///   `tmux has-session` finds the same-id session; otherwise fall back to
    ///   a normal new shell (never creates a fresh tmux session on restore).
    /// - Missing tmux: print one warning line and fall back to the normal shell.
    public func script(
        sessionName: String,
        cwd: String?,
        fallbackCommand: String,
        isRestore: Bool
    ) -> String {
        let quotedName = Self.singleQuote(sessionName)
        let warning = "printf '%s\\n' '[cmdr] tmux is not installed; falling back to a normal shell.' >&2"
        if isRestore {
            return [
                "if command -v tmux >/dev/null 2>&1; then",
                "if tmux has-session -t \(quotedName) >/dev/null 2>&1; then exec tmux attach-session -t \(quotedName); fi;",
                "else \(warning); fi;",
                "exec \(fallbackCommand)",
            ].joined(separator: " ")
        }
        let trimmedCwd = cwd?.trimmingCharacters(in: .whitespacesAndNewlines)
        let newSession: String
        if let trimmedCwd, !trimmedCwd.isEmpty {
            newSession = "exec tmux new-session -A -s \(quotedName) -c \(Self.singleQuote(trimmedCwd))"
        } else {
            newSession = "exec tmux new-session -A -s \(quotedName)"
        }
        return [
            "if ! command -v tmux >/dev/null 2>&1; then \(warning); exec \(fallbackCommand); fi;",
            newSession,
        ].joined(separator: " ")
    }

    /// Single-quotes a value for POSIX shells and argv parsers.
    static func singleQuote(_ value: String) -> String {
        "'" + value.replacingOccurrences(of: "'", with: "'\\''") + "'"
    }
}
