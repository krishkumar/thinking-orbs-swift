import CoreGraphics

/**
 The six shipped states — each a hand-tuned animation:
 - ``working``   — particles on tilted orbits
 - ``searching`` — a scan meridian sweeps a dotted globe
 - ``solving``   — bands scramble in quarter turns, then click back
 - ``listening`` — a waveform rolls through latitude rings
 - ``composing`` — an undulating multi-band sash
 - ``shaping``   — a dotted outline morphs circle → triangle → square
 */
public enum OrbState: String, CaseIterable, Sendable, Hashable {
    case working
    case searching
    case solving
    case listening
    case composing
    case shaping

    /// The default accessibility label for this state.
    public var defaultLabel: String {
        switch self {
        case .working: return "Working…"
        case .searching: return "Searching…"
        case .solving: return "Solving…"
        case .listening: return "Listening…"
        case .composing: return "Composing…"
        case .shaping: return "Shaping…"
        }
    }
}

/**
 Rendered size in points. Exactly two tuned presets ship: 64
 (chat-avatar scale) and 20 (inline-text scale). Each size carries its own
 dot count, dot size and speed tuning — they are separate designs, not a
 scale factor.
 */
public enum OrbSize: Int, CaseIterable, Sendable, Hashable {
    /// 64 pt — chat-avatar scale.
    case large = 64
    /// 20 pt — inline-text scale.
    case small = 20

    /// The side length in points.
    public var points: CGFloat { CGFloat(rawValue) }
}

/**
 Theme mode.

 - ``auto`` (default) follows the SwiftUI `colorScheme` environment, so it
   picks up the host app's light/dark mode — including live changes and any
   `.preferredColorScheme` or `.environment(\.colorScheme, …)` override
   applied above the orb.
 - ``dark`` / ``light`` pin the palette regardless of context.

 `dark` renders light ink on the transparent canvas (for dark backgrounds);
 `light` renders dark ink (for light backgrounds).
 */
public enum OrbTheme: String, CaseIterable, Sendable, Hashable {
    case auto
    case dark
    case light
}
