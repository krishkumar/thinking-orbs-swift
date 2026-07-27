# ThinkingOrbs

Dotted thought-orb loading indicators for AI & agent UIs. Six hand-tuned animated states, each shipped at two purpose-tuned sizes, drawn with plain filled circles in a SwiftUI `Canvas`: no Metal, no shaders, no image assets.

By [Krishna Kumar](https://github.com/krishkumar). A SwiftUI port of Jakub Antalik's [thinking-orbs](https://github.com/Jakubantalik/thinking-orbs), carrying no JavaScript: the engine is ported to Swift and verified frame-for-frame against the canvas original (see [Parity](#parity)).

## Install

Swift Package Manager:

```swift
.package(url: "https://github.com/krishkumar/thinking-orbs-swift.git", from: "0.1.0")
```

```swift
.product(name: "ThinkingOrbs", package: "thinking-orbs-swift")
```

Requires iOS 15 · macOS 12 · tvOS 15 · watchOS 8 · visionOS 1.

## Quick start

```swift
import ThinkingOrbs

struct Status: View {
    var body: some View {
        ThinkingOrb(.searching)
    }
}
```

## States

Six verbs an agent can be doing, each a distinct animation:

```swift
ThinkingOrb(.working)    // particles on tilted orbits
ThinkingOrb(.searching)  // a scan meridian sweeps a dotted globe
ThinkingOrb(.solving)    // bands scramble, then click back solved
ThinkingOrb(.listening)  // a waveform rolls through the rings
ThinkingOrb(.composing)  // an undulating multi-band sash
ThinkingOrb(.shaping)    // dotted outline: circle → triangle → square
```

## Sizes

Two tuned presets, separate designs rather than a scale factor. `.large` (64 pt) for chat-avatar scale, `.small` (20 pt) for inline-text scale. Each carries its own dot count, dot size and speed tuning:

```swift
ThinkingOrb(.working, size: .large)
ThinkingOrb(.working, size: .small)
```

The view sizes itself; no `.frame` needed.

## Theme

Strictly monochrome (light ink for dark backgrounds, dark ink for light backgrounds), with the mode picked automatically from the environment:

```swift
ThinkingOrb(.working, theme: .auto)   // default, follows the colour scheme
ThinkingOrb(.working, theme: .dark)   // pin: light dots for dark backgrounds
ThinkingOrb(.working, theme: .light)  // pin: dark dots for light backgrounds
```

`.auto` reads `@Environment(\.colorScheme)`, so it follows the system appearance and any `.preferredColorScheme(_:)` or `.environment(\.colorScheme, _:)` override applied above the orb, updating live.

## Other parameters

```swift
ThinkingOrb(
    .solving,
    size: .small,
    speed: 1.5,               // multiplier on the preset's baked speed
    paused: false,            // freeze on the current frame
    label: "Analysing repository…"  // overrides the per-state default
)
```

## Accessibility & performance

- Ships as one accessibility element with the `.isImage` trait and a sensible per-state label (`"Searching…"`, …).
- Reduce Motion renders a static representative frame, with no animation, and still follows the live colour scheme.
- Frames are driven by `TimelineView(.animation)`, so SwiftUI stops them for free when the view is off screen or the app is not foregrounded. One shared clock epoch keeps every orb on screen in phase.
- Plain `Canvas` circle fills: no blurs, no `Metal`, no `drawingGroup()`. A 64 pt orb is a few hundred fills a frame.

## Previews & screenshots

![every state, both sizes](Screenshots/states-light.png)

The same six states on a dark substrate, where `theme: .auto` follows the environment:

![the same, dark](Screenshots/states-dark.png)

`shaping` walks circle → triangle → square. One frame can't show that, so this sheet pins six instants of a single cycle. Note the dot spacing stays even all the way through the morph:

![the shaping cycle](Screenshots/cycle.png)

In a transcript, at 64 pt, and inline with body text at 20 pt:

![agent transcript](Screenshots/chat.png)
![inline with text](Screenshots/inline.png)
![gallery cards](Screenshots/cards.png)

The scenes live in `Sources/ThinkingOrbsPreviews/PreviewScenes.swift`, each with a `#Preview` in `Previews.swift`. Open that file in Xcode and the canvas animates them live.

Regenerate the images with:

```bash
swift run ThinkingOrbsSnapshots Screenshots 3   # output dir, @3x
```

The renderer pins every orb to a fixed instant (via an `@_spi(Snapshots)` initialiser), so re-running produces byte-identical PNGs instead of churning the images on each commit. Pass `live` as a third argument to capture the running clock instead.

Two previews have no screenshot on purpose: `Speeds`, because a still can't show a speed multiplier, and `Gallery`, because `ImageRenderer` cannot rasterise AppKit-backed controls or lazy stacks. `Cards` is its static stand-in.

## Demo

```bash
swift run ThinkingOrbsDemo   # macOS: every state, both sizes, live speed/pause/theme controls
```

`Sources/ThinkingOrbsPreviews/Gallery.swift` is a plain SwiftUI view, so drop it into an iOS target as-is.

## Parity

`Tests/ThinkingOrbsTests/Fixtures/golden-frames.json` holds 48 frames recorded from the upstream JavaScript engine: the real draw calls (position, radius, grey, alpha, in z-order) for every state × size, at three points on the clock, on both substrates. `swift test` replays each one and asserts the Swift port emits the same ops.

To re-record after an upstream engine change, see the header of `Scripts/record-goldens.mjs`.

```bash
swift test
```

## Structure

```
Sources/ThinkingOrbs/          the library
  ThinkingOrb.swift   the view: clock, theme, reduce-motion, accessibility
  Core.swift          Dot, projection, z-sorted painter, radius scaling
  Profiles.swift      base density profiles + the count/radius multipliers
  Presets.swift       the shipped tuning table (6 states × 2 sizes)
  Modes/              one file per mode family: orbits, lattice, ribbon, morph
Sources/ThinkingOrbsPreviews/  the scenes, shared by the canvas, demo and renderer
Sources/ThinkingOrbsDemo/      the macOS gallery app
Sources/ThinkingOrbsSnapshots/ writes Screenshots/*.png
```

## Attribution

This package (the Swift engine, the SwiftUI view, the preview scenes and the
parity harness) is by **Krishna Kumar** ([@krishkumar](https://github.com/krishkumar)).

The design it ports is Jakub Antalik's: the engine, the six states and their
tuning come from [thinking-orbs](https://github.com/Jakubantalik/thinking-orbs),
the web original, with a [live demo](https://orbs.jakubantalik.com). The parity
fixture exists precisely so this stays a port rather than a reinterpretation.

## License

MIT. Copyright © 2026 Jakub Antalik (original engine and design) and
Krishna Kumar (SwiftUI port). See [LICENSE](LICENSE).
