// One state's card: both sizes side by side, the state key and its
// accessibility label. Shared by the interactive gallery and the static
// card sheet so the demo and the screenshots can't drift apart.

import SwiftUI
import ThinkingOrbs

@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, *)
public struct OrbCard: View {
    private let state: OrbState
    private let theme: OrbTheme
    private let speed: Double
    private let paused: Bool
    /// When set, both orbs render this fixed instant instead of animating.
    private let phase: Double?

    public init(
        _ state: OrbState,
        theme: OrbTheme = .auto,
        speed: Double = 1,
        paused: Bool = false,
        phase: Double? = nil
    ) {
        self.state = state
        self.theme = theme
        self.speed = speed
        self.paused = paused
        self.phase = phase
    }

    private var isDark: Bool {
        theme == .dark
    }

    public var body: some View {
        VStack(spacing: 14) {
            HStack(alignment: .center, spacing: 20) {
                orb(.large)
                orb(.small)
            }
            .frame(height: 72)

            VStack(spacing: 2) {
                Text(state.rawValue)
                    .font(.system(.callout, design: .monospaced))
                Text(state.defaultLabel)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(isDark ? Color(white: 0.12) : .white)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isDark ? Color(white: 0.22) : Color(white: 0.88))
        )
    }

    @ViewBuilder
    private func orb(_ size: OrbSize) -> some View {
        if let phase {
            FrozenOrb(state, size, phase, theme: theme)
        } else {
            ThinkingOrb(state, size: size, theme: theme, speed: speed, paused: paused)
        }
    }
}
