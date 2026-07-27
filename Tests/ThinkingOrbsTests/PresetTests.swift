// The tuning table and the multiplier machinery that scales it.

import Testing
@testable import ThinkingOrbs

@Test("every state × size pair resolves to a drawable frame")
func allPairsDraw() {
    for state in OrbState.allCases {
        for size in OrbSize.allCases {
            let r = resolvePreset(state, size)
            let dots = modeDraw(r.mode)(Double(size.rawValue), 1.0, r.opts)
            #expect(!dots.isEmpty, "\(state)/\(size) drew nothing")
            #expect(r.speed > 0)
            for d in dots {
                #expect(d.x.isFinite && d.y.isFinite && d.z.isFinite, "\(state)/\(size) has a NaN")
                #expect(d.r > 0, "\(state)/\(size) has a non-positive radius")
            }
        }
    }
}

@Test("lattice counts take √scale so the total dot count scales linearly")
func latticePairsTakeSquareRoot() {
    let scaled = scaleCounts(BaseProfiles.globe, 0.42)
    // 17 × √0.42 = 11.02 → 11, 44 × √0.42 = 28.5 → 29
    #expect(scaled.latRings == 11)
    #expect(scaled.lonDensity == 29)
    // untouched keys survive
    #expect(scaled.rBase == BaseProfiles.globe.rBase)
}

@Test("flat lists scale linearly and never fall below one")
func flatListsScaleLinearly() {
    let scaled = scaleCounts(BaseProfiles.orbits, 0.238)
    #expect(scaled.orbitN == 3) // 12 × 0.238 = 2.856
    #expect(scaled.ghostN == 10) // 40 × 0.238 = 9.52
    #expect(scaled.particles == 3) // particles is not a scaled count
    #expect(scaleCounts(BaseProfiles.orbits, 0.0001).orbitN == 1)
}

@Test("radius scaling moves every radius key together")
func radiiScaleTogether() {
    let scaled = scaleRadii(BaseProfiles.rubik, 1.05)
    #expect(scaled.rBase == 0.6 * 1.05)
    #expect(scaled.rDepth == 1.7 * 1.05)
    #expect(scaled.rActive == 0.3 * 1.05)
    // rMin is a floor, not a dot radius — it must not scale
    #expect(scaled.rMin == BaseProfiles.rubik.rMin)
}

@Test("presets carry their extras through the scaling")
func presetExtrasSurvive() {
    let ribbon = resolvePreset(.composing, .large)
    #expect(ribbon.opts.spin == 0)
    #expect(ribbon.opts.bandMul == 3.9)
    #expect(ribbon.opts.rBase == 1.1 * 0.85)

    let globe = resolvePreset(.searching, .small)
    #expect(globe.opts.scanMul == 4.335)
    #expect(globe.opts.dimBase == 0.45)
}

@Test("each state maps to its own mode")
func statesMapToDistinctModes() {
    let modes = OrbState.allCases.map { resolvePreset($0, .large).mode }
    #expect(Set(modes).count == OrbState.allCases.count)
}
