// Density profiles + the multiplier machinery that scales them. The base
// rows are inkform's `fine` profiles; each shipped preset (state × size)
// applies count / radius multipliers on top, resolved once per pair.

import Foundation

/// Per-mode draw options. Every field is optional: `nil` means "the draw's
/// own default", exactly as in the JS engine, so the multiplier machinery
/// can tell "unset" from "set to something".
struct ModeOpts {
    // counts — 2-D lattices come in pairs, flat lists stand alone
    var latRings: Int?
    var rings: Int?
    var lonDensity: Int?
    var lanes: Int?
    var segs: Int?
    var orbitN: Int?
    var ghostN: Int?
    var particles: Int?
    var moveCount: Int?
    /// Morph outline sampling density.
    var iconD: Double?

    // radii
    var rBase: Double?
    var rDepth: Double?
    var rActive: Double?
    var rDot: Double?
    var ghostR: Double?
    var partR: Double?
    var partRDepth: Double?
    var rBoost: Double?
    var rMin: Double?
    var rsPow: Double?

    // ink
    var inkFar: Double?
    var inkSpan: Double?
    var ghostA: Double?

    // per-preset extras
    var scanMul: Double?
    var dimBase: Double?
    var spin: Double?
    var bandMul: Double?
    var wobMul: Double?
    var spread: Double?
}

@inline(__always)
private func scaledCount(_ v: Int, _ mul: Double, floor: Int) -> Int {
    max(floor, Int((Double(v) * mul).rounded()))
}

/**
 Scale dot counts by `scale`.

 2-D lattices (rings × dots-per-ring) come in pairs — each side takes
 √scale so the TOTAL dot count scales by `scale`; flat lists scale
 linearly.
 */
func scaleCounts(_ opts: ModeOpts, _ scale: Double) -> ModeOpts {
    var out = opts
    let rt = scale.squareRoot()

    // pairs, in priority order — `lonDensity` belongs to whichever ring
    // key is present, and is never scaled twice
    if let a = out.latRings, let b = out.lonDensity {
        out.latRings = scaledCount(a, rt, floor: 2)
        out.lonDensity = scaledCount(b, rt, floor: 2)
    } else if let a = out.rings, let b = out.lonDensity {
        out.rings = scaledCount(a, rt, floor: 2)
        out.lonDensity = scaledCount(b, rt, floor: 2)
    }
    if let a = out.lanes, let b = out.segs {
        out.lanes = scaledCount(a, rt, floor: 2)
        out.segs = scaledCount(b, rt, floor: 2)
    }

    if let v = out.orbitN { out.orbitN = scaledCount(v, scale, floor: 1) }
    if let v = out.ghostN { out.ghostN = scaledCount(v, scale, floor: 1) }
    if let v = out.iconD { out.iconD = max(0.02, v * scale) }
    return out
}

/// Scale every key that sets a dot's rendered radius — keeps a dot's
/// near/far falloff intact while shrinking or growing the mark.
func scaleRadii(_ opts: ModeOpts, _ scale: Double) -> ModeOpts {
    var out = opts
    if let v = out.rBase { out.rBase = v * scale }
    if let v = out.rDepth { out.rDepth = v * scale }
    if let v = out.rActive { out.rActive = v * scale }
    if let v = out.rDot { out.rDot = v * scale }
    if let v = out.ghostR { out.ghostR = v * scale }
    if let v = out.partR { out.partR = v * scale }
    if let v = out.partRDepth { out.partRDepth = v * scale }
    return out
}

/// Base (fine) profiles per mode, before preset multipliers.
enum BaseProfiles {
    static let globe = ModeOpts(
        latRings: 17, lonDensity: 44,
        rBase: 0.6, rDepth: 1.7, rBoost: 1.0, rMin: 0.3, rsPow: 0.6,
        inkFar: 0.62, inkSpan: 0.54
    )

    static let orbits = ModeOpts(
        orbitN: 12, ghostN: 40, particles: 3,
        ghostR: 0.9, partR: 1.2, partRDepth: 1.6, rMin: 0.3, rsPow: 0.6,
        ghostA: 0.5
    )

    static let rubik = ModeOpts(
        latRings: 15, lonDensity: 40, moveCount: 14,
        rBase: 0.6, rDepth: 1.7, rActive: 0.3, rMin: 0.3, rsPow: 0.6,
        inkFar: 0.62, inkSpan: 0.54
    )

    static let wave = ModeOpts(
        rings: 15, lonDensity: 40,
        rBase: 0.6, rDepth: 1.7, rMin: 0.3, rsPow: 0.6
    )

    static let ribbon = ModeOpts(
        lanes: 5, segs: 88, ghostN: 150,
        rBase: 1.1, rDepth: 1.7, rMin: 0.3, rsPow: 0.6
    )

    static let morph = ModeOpts(
        iconD: 1,
        rDot: 0.021, rMin: 0.25
    )

    static func of(_ mode: ModeKey) -> ModeOpts {
        switch mode {
        case .globe: return globe
        case .orbits: return orbits
        case .rubik: return rubik
        case .wave: return wave
        case .ribbon: return ribbon
        case .morph: return morph
        }
    }
}
