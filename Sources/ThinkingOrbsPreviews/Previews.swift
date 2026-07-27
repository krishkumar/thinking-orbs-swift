// Xcode canvas entry points. Open this file and hit the canvas — every
// scene animates live, because none of them pass a `phase`.
//
// `swift run ThinkingOrbsSnapshots` renders the same scenes to PNG, with
// the clock pinned so the images are reproducible.

#if DEBUG
import SwiftUI
import ThinkingOrbs

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
#Preview("States — light") {
    StatesSheet()
        .environment(\.colorScheme, .light)
        .frame(width: 620, height: 460)
}

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
#Preview("States — dark") {
    StatesSheet()
        .environment(\.colorScheme, .dark)
        .frame(width: 620, height: 460)
}

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
#Preview("Cards") {
    CardsSheet()
        .frame(width: 820, height: 430)
}

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
#Preview("Chat") {
    ChatSheet()
        .frame(width: 560, height: 300)
}

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
#Preview("Inline") {
    InlineSheet()
        .frame(width: 560, height: 262)
}

/// Static by design — six pinned instants of one morph cycle.
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
#Preview("Shaping cycle") {
    CycleSheet()
        .frame(width: 760, height: 195)
}

/// Live-only: a still can't show a speed multiplier, so this one has no
/// screenshot.
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
#Preview("Speeds") {
    SpeedSheet()
        .frame(width: 560, height: 220)
}

/// Live-only: `ImageRenderer` can't rasterise the controls or the lazy
/// grid, so this one has no screenshot either — see `CardsSheet`.
#if os(macOS) || os(iOS)
@available(iOS 17.0, macOS 14.0, *)
#Preview("Gallery") {
    Gallery()
        .frame(width: 860, height: 620)
}
#endif
#endif
