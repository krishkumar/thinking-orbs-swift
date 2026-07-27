// The shipped tunings: six states × two sizes, baked from the inkform
// mini-page tuning session. `count`/`size` are multipliers over the base
// fine profiles; `speed` multiplies the shared clock. Every pair is
// resolved once, up front — the render loop only ever sees plain numbers.

import Foundation

enum ModeKey: String, CaseIterable, Hashable {
    case orbits, globe, rubik, wave, ribbon, morph
}

let STATE_TO_MODE: [OrbState: ModeKey] = [
    .working: .orbits,
    .searching: .globe,
    .solving: .rubik,
    .listening: .wave,
    .composing: .ribbon,
    .shaping: .morph
]

private struct Preset {
    var speed: Double
    var count: Double
    var size: Double
    /// Extra mode opts merged verbatim after scaling.
    var extra: ((inout ModeOpts) -> Void)?

    init(speed: Double, count: Double, size: Double, extra: ((inout ModeOpts) -> Void)? = nil) {
        self.speed = speed
        self.count = count
        self.size = size
        self.extra = extra
    }
}

private let PRESETS: [ModeKey: [OrbSize: Preset]] = [
    .orbits: [
        .large: Preset(speed: 1.885, count: 1, size: 1),
        .small: Preset(speed: 3.9, count: 0.238, size: 2.4)
    ],
    .globe: [
        .large: Preset(speed: 2.015, count: 0.42, size: 1.15) { $0.scanMul = 4.08; $0.dimBase = 0.45 },
        .small: Preset(speed: 2.665, count: 0.105, size: 1.75) { $0.scanMul = 4.335; $0.dimBase = 0.45 }
    ],
    .rubik: [
        .large: Preset(speed: 1.82, count: 0.35, size: 1.05),
        .small: Preset(speed: 1.95, count: 0.088, size: 1.9)
    ],
    .wave: [
        .large: Preset(speed: 4.388, count: 0.341, size: 1),
        .small: Preset(speed: 3.998, count: 0.105, size: 1.6)
    ],
    .ribbon: [
        .large: Preset(speed: 2.34, count: 0.25, size: 0.85) { $0.spin = 0; $0.bandMul = 3.9; $0.wobMul = 1 },
        .small: Preset(speed: 3.12, count: 0.051, size: 1.073) { $0.spin = 0; $0.bandMul = 4.94; $0.wobMul = 1 }
    ],
    .morph: [
        .large: Preset(speed: 2.405, count: 0.54, size: 0.395) { $0.spread = 1.45 },
        .small: Preset(speed: 2.08, count: 0.53, size: 1.011) { $0.spread = 1.45 }
    ]
]

struct Resolved {
    var mode: ModeKey
    var speed: Double
    var opts: ModeOpts
}

private struct PresetKey: Hashable {
    var state: OrbState
    var size: OrbSize
}

/// All twelve (state, size) pairs, resolved once on first use.
private let RESOLVED: [PresetKey: Resolved] = {
    var table: [PresetKey: Resolved] = [:]
    for state in OrbState.allCases {
        for size in OrbSize.allCases {
            let mode = STATE_TO_MODE[state]!
            let preset = PRESETS[mode]![size]!
            var opts = BaseProfiles.of(mode)
            if preset.count != 1 { opts = scaleCounts(opts, preset.count) }
            if preset.size != 1 { opts = scaleRadii(opts, preset.size) }
            preset.extra?(&opts)
            table[PresetKey(state: state, size: size)] = Resolved(mode: mode, speed: preset.speed, opts: opts)
        }
    }
    return table
}()

/// Resolve a (state, size) pair to its mode + fully-scaled draw options.
func resolvePreset(_ state: OrbState, _ size: OrbSize) -> Resolved {
    RESOLVED[PresetKey(state: state, size: size)]!
}
