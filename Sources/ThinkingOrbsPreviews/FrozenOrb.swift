// The one place that reaches for the snapshot SPI: an orb pinned to a
// fixed instant, so documentation stills and rendered screenshots don't
// catch a different frame every run.

import SwiftUI
@_spi(Snapshots) import ThinkingOrbs

@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, *)
struct FrozenOrb: View {
    private let state: OrbState
    private let size: OrbSize
    private let theme: OrbTheme
    private let phase: Double

    init(_ state: OrbState, _ size: OrbSize, _ phase: Double, theme: OrbTheme = .auto) {
        self.state = state
        self.size = size
        self.phase = phase
        self.theme = theme
    }

    var body: some View {
        ThinkingOrb(state, size: size, theme: theme, frozenAt: phase)
    }
}
