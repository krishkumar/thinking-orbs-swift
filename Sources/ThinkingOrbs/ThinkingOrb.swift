// The ThinkingOrb view. One shared clock keeps every orb on screen in
// phase; SwiftUI's TimelineView drives the frames and stops them for
// free when the view is off screen or the app is backgrounded.
// Reduced-motion users get a static representative frame that still
// follows the live colour scheme.

import SwiftUI

/// The process-wide zero point for the orb clock. Shared by every
/// instance, so orbs mounted at different moments still spin in phase.
private let clockEpoch = Date.timeIntervalSinceReferenceDate

/// Dotted thought-orb loading indicator for AI & agent UIs.
///
/// ```swift
/// ThinkingOrb(.searching)
/// ThinkingOrb(.solving, size: .small, speed: 1.5)
/// ```
@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, *)
public struct ThinkingOrb: View {
    private let state: OrbState
    private let size: OrbSize
    private let theme: OrbTheme
    private let speed: Double
    private let paused: Bool
    private let label: String?
    /// Set only by the snapshot SPI: pins the clock to one instant.
    private let frozenPhase: Double?

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// - Parameters:
    ///   - state: Which animation to show. Defaults to ``OrbState/working``.
    ///   - size: Tuned size preset — `.large` (64 pt) or `.small` (20 pt).
    ///   - theme: Theme mode; `.auto` follows the environment colour scheme.
    ///   - speed: Multiplier on top of the preset's baked speed.
    ///   - paused: Freeze the animation on the current frame.
    ///   - label: Accessibility label; defaults to the per-state one.
    public init(
        _ state: OrbState = .working,
        size: OrbSize = .large,
        theme: OrbTheme = .auto,
        speed: Double = 1,
        paused: Bool = false,
        label: String? = nil
    ) {
        self.state = state
        self.size = size
        self.theme = theme
        self.speed = speed
        self.paused = paused
        self.label = label
        self.frozenPhase = nil
    }

    /// Renders one fixed instant of the animation instead of running the
    /// clock — for documentation stills and snapshot rendering, where a
    /// live spinner would produce a different image every run.
    ///
    /// - Parameter phase: Engine time in seconds, before the speed
    ///   multiplier. The Reduce Motion frame is `0.6`.
    @_spi(Snapshots)
    public init(
        _ state: OrbState = .working,
        size: OrbSize = .large,
        theme: OrbTheme = .auto,
        label: String? = nil,
        frozenAt phase: Double
    ) {
        self.state = state
        self.size = size
        self.theme = theme
        self.speed = 1
        self.paused = true
        self.label = label
        self.frozenPhase = phase
    }

    private var isDark: Bool {
        switch theme {
        case .auto: return colorScheme == .dark
        case .dark: return true
        case .light: return false
        }
    }

    public var body: some View {
        let resolved = resolvePreset(state, size)
        let draw = modeDraw(resolved.mode)
        let effSpeed = resolved.speed * speed
        let side = Double(size.rawValue)
        let dark = isDark

        Group {
            if reduceMotion || frozenPhase != nil {
                // reduced motion (or a pinned snapshot) → one static,
                // deterministic frame
                let t = frozenPhase ?? 0.6
                Canvas(opaque: false, colorMode: .nonLinear, rendersAsynchronously: false) { context, _ in
                    paintFrame(context, draw, side, t, dark, resolved.opts)
                }
            } else {
                TimelineView(.animation(minimumInterval: nil, paused: paused)) { timeline in
                    Canvas(opaque: false, colorMode: .nonLinear, rendersAsynchronously: false) { context, _ in
                        let t = (timeline.date.timeIntervalSinceReferenceDate - clockEpoch) * effSpeed
                        paintFrame(context, draw, side, t, dark, resolved.opts)
                    }
                }
            }
        }
        .frame(width: size.points, height: size.points)
        .accessibilityElement()
        .accessibilityLabel(Text(label ?? state.defaultLabel))
        .accessibilityAddTraits(.isImage)
    }
}

/// Build one frame's dots and paint them.
@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, *)
private func paintFrame(
    _ context: GraphicsContext,
    _ draw: ModeDraw,
    _ size: Double,
    _ t: Double,
    _ dark: Bool,
    _ opts: ModeOpts
) {
    var dots = draw(size, t, opts)
    paint(context, &dots, dark: dark, rMin: opts.rMin ?? 0.3)
}
