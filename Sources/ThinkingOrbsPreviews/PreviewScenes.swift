// The preview scenes, in one place so the Xcode canvas, the demo app and
// the screenshot renderer all show the same thing. Each scene is a plain
// SwiftUI view — nothing here is preview-only magic.
//
// Every scene takes an optional `phase`. Left nil (what the `#Preview`s
// pass) the orbs animate off the live clock; given a value, they pin to
// that instant so `swift run ThinkingOrbsSnapshots` produces the same
// PNGs every run instead of catching a random frame.

import SwiftUI
import ThinkingOrbs

// MARK: - scene registry

/// The scenes the screenshot renderer walks. `SpeedSheet` and `Gallery`
/// are deliberately absent: a still can't show a speed multiplier, and
/// `ImageRenderer` cannot rasterise AppKit-backed controls or lazy
/// stacks. Both still have `#Preview`s, where they animate.
@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, *)
public enum OrbPreviewScene: String, CaseIterable, Sendable {
    case statesLight = "states-light"
    case statesDark = "states-dark"
    case cards
    case chat
    case inline
    case cycle

    /// The scheme the scene is designed to be read in — the renderer pins
    /// it so `theme: .auto` resolves the way the canvas shows it.
    public var colorScheme: ColorScheme {
        switch self {
        case .statesDark: return .dark
        default: return .light
        }
    }

    /// Fixed render size, so screenshots stay stable across runs.
    public var size: CGSize {
        switch self {
        case .statesLight, .statesDark: return CGSize(width: 620, height: 460)
        case .cards: return CGSize(width: 820, height: 430)
        case .chat: return CGSize(width: 560, height: 300)
        case .inline: return CGSize(width: 560, height: 262)
        case .cycle: return CGSize(width: 760, height: 195)
        }
    }

    /// The instant each scene is pinned to for its screenshot. Well into
    /// the animation, so nothing is caught in its opening frame.
    public var snapshotPhase: Double { 4.2 }

    @ViewBuilder
    public func content(phase: Double?) -> some View {
        switch self {
        case .statesLight, .statesDark: StatesSheet(phase: phase)
        case .cards: CardsSheet(phase: phase)
        case .chat: ChatSheet(phase: phase)
        case .inline: InlineSheet(phase: phase)
        case .cycle: CycleSheet()
        }
    }
}

/// An orb that animates, or holds one instant when `phase` is set.
@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, *)
@ViewBuilder
func orb(_ state: OrbState, _ size: OrbSize, phase: Double?) -> some View {
    if let phase {
        FrozenOrb(state, size, phase)
    } else {
        ThinkingOrb(state, size: size)
    }
}

// MARK: - every state, both sizes

/// The contact sheet: all six states at 64 and 20 pt, on whichever
/// substrate the environment is in.
@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, *)
public struct StatesSheet: View {
    @Environment(\.colorScheme) private var scheme
    private let phase: Double?

    public init(phase: Double? = nil) {
        self.phase = phase
    }

    public var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("state").frame(width: 110, alignment: .leading)
                Text("64 pt").frame(width: 90)
                Text("20 pt").frame(width: 70)
                Text("label").frame(maxWidth: .infinity, alignment: .leading)
            }
            .font(.system(size: 11, weight: .medium, design: .monospaced))
            .foregroundColor(.secondary)
            .padding(.bottom, 10)

            ForEach(OrbState.allCases, id: \.self) { state in
                HStack {
                    Text(state.rawValue)
                        .font(.system(size: 13, design: .monospaced))
                        .frame(width: 110, alignment: .leading)
                    orb(state, .large, phase: phase)
                        .frame(width: 90)
                    orb(state, .small, phase: phase)
                        .frame(width: 70)
                    Text(state.defaultLabel)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.vertical, 4)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(scheme == .dark ? Color(white: 0.07) : Color.white)
    }
}

// MARK: - the gallery's cards, without the controls

/// What the demo app shows, minus the interactive header — a plain grid
/// so it rasterises.
@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, *)
public struct CardsSheet: View {
    private let phase: Double?
    private let rows = [
        Array(OrbState.allCases[0..<3]),
        Array(OrbState.allCases[3..<6])
    ]

    public init(phase: Double? = nil) {
        self.phase = phase
    }

    public var body: some View {
        VStack(spacing: 16) {
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                HStack(spacing: 16) {
                    ForEach(row, id: \.self) { state in
                        OrbCard(state, theme: .light, phase: phase)
                    }
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(white: 0.97))
    }
}

// MARK: - in situ: an agent transcript

/// What the orbs are actually for — a 64 pt orb in the avatar slot while
/// the agent works.
@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, *)
public struct ChatSheet: View {
    private let phase: Double?
    private let rows: [(OrbState, String)] = [
        (.searching, "Searching the repository for the failing test…"),
        (.solving, "Working out why the CJS build resolves twice."),
        (.composing, "Drafting the patch notes.")
    ]

    public init(phase: Double? = nil) {
        self.phase = phase
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                HStack(alignment: .top, spacing: 14) {
                    orb(row.0, .large, phase: phase)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(row.0.defaultLabel)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.secondary)
                        Text(row.1)
                            .font(.system(size: 14))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.primary.opacity(0.06))
                            )
                    }
                    Spacer(minLength: 0)
                }
            }
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.white)
    }
}

// MARK: - the 20 pt design, inline with text

/// The small preset is its own design, tuned to sit on a line of body text.
@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, *)
public struct InlineSheet: View {
    private let phase: Double?

    public init(phase: Double? = nil) {
        self.phase = phase
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            ForEach(OrbState.allCases, id: \.self) { state in
                HStack(spacing: 10) {
                    orb(state, .small, phase: phase)
                    Text(state.defaultLabel)
                        .font(.system(size: 15))
                }
            }
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.white)
    }
}

// MARK: - one animation, laid out over time

/// `shaping` walks circle → triangle → square; a single frame can't show
/// that, so this sheet pins six instants across one full cycle.
@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, *)
public struct CycleSheet: View {
    // The cycle is 3 × (1.4 hold + 0.9 morph): circle holds to 1.4 and
    // morphs to 2.3, triangle to 3.7 / 4.6, square to 6.0 / 6.9. These six
    // land on hold, half-morph, hold, half-morph, hold, half-morph.
    private let phases: [Double] = [0.7, 1.85, 2.9, 4.15, 5.3, 6.45]

    public init() {}

    public var body: some View {
        VStack(spacing: 16) {
            Text("shaping — one cycle, six instants")
                .font(.system(size: 12, design: .monospaced))
                .foregroundColor(.secondary)
            HStack(spacing: 24) {
                ForEach(phases, id: \.self) { p in
                    VStack(spacing: 8) {
                        FrozenOrb(.shaping, .large, p)
                        Text(String(format: "t=%.2f", p))
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
    }
}
