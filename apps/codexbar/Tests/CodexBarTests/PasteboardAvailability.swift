import AppKit
import Testing

/// A process without a login session (for example a CI runner started by a LaunchDaemon for a user that never
/// logs in) has no pasteboard service (`com.apple.pboard`), so no pasteboard can be created there. Tests that write
/// to a real pasteboard use `.requiresPasteboard` and run wherever a pasteboard actually works.
enum PasteboardAvailability {
    static let canCreatePasteboard: Bool = {
        let pasteboard = NSPasteboard.withUniqueName()
        defer { pasteboard.releaseGlobally() }
        pasteboard.clearContents()
        guard pasteboard.setString("probe", forType: .string) else { return false }
        return pasteboard.string(forType: .string) == "probe"
    }()
}

extension Trait where Self == ConditionTrait {
    /// Enables a test only where a pasteboard can be created and written.
    static var requiresPasteboard: Self {
        .enabled(
            if: PasteboardAvailability.canCreatePasteboard,
            "CI runners without a login session have no pasteboard service")
    }
}
