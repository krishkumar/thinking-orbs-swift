// Parity with the JavaScript engine.
//
// `Fixtures/golden-frames.json` was recorded from the canvas engine on
// `main` by capturing its actual draw calls (arc + fillStyle, in draw
// order) for a grid of state × size × time × theme. Each frame stores the
// total op count plus a stride-sampled slice of the ops, so a regression
// in geometry, z-ordering, ink or alpha shows up here.

import Foundation
import Testing
@testable import ThinkingOrbs

private struct GoldenFile: Decodable {
    var frames: [GoldenFrame]
}

private struct GoldenFrame: Decodable {
    var state: String
    var size: Int
    var t: Double
    var dark: Bool
    var speed: Double
    var mode: String
    var count: Int
    var stride: Int
    /// Each row is `[index, x, y, r, gray, alpha]`.
    var samples: [[Double]]
}

private func loadGolden() throws -> [GoldenFrame] {
    let url = try #require(Bundle.module.url(forResource: "golden-frames", withExtension: "json"))
    let data = try Data(contentsOf: url)
    return try JSONDecoder().decode(GoldenFile.self, from: data).frames
}

/// Trig differs between V8's fdlibm and Apple's libm by a couple of ulp,
/// which is far below anything visible at 64 pt.
private let tol = 1e-6

@Test("every golden frame reproduces, op for op")
func goldenFramesMatch() throws {
    let frames = try loadGolden()
    #expect(frames.count == 48)

    for f in frames {
        let state = try #require(OrbState(rawValue: f.state))
        let size = try #require(OrbSize(rawValue: f.size))
        let resolved = resolvePreset(state, size)

        #expect(resolved.mode.rawValue == f.mode, "mode for \(f.state)")
        #expect(resolved.speed == f.speed, "speed for \(f.state)/\(f.size)")

        var dots = modeDraw(resolved.mode)(Double(f.size), f.t, resolved.opts)
        let ops = splats(&dots, dark: f.dark, rMin: resolved.opts.rMin ?? 0.3)

        let label = "\(f.state)/\(f.size)/t=\(f.t)/dark=\(f.dark)"
        #expect(ops.count == f.count, "op count for \(label)")
        guard ops.count == f.count else { continue }

        for row in f.samples {
            let i = Int(row[0])
            let op = ops[i]
            #expect(abs(op.x - row[1]) < tol, "x at \(i) in \(label)")
            #expect(abs(op.y - row[2]) < tol, "y at \(i) in \(label)")
            #expect(abs(op.r - row[3]) < tol, "r at \(i) in \(label)")
            // grey is 8-bit quantised on both sides; allow one step of slack
            #expect(abs(op.gray - row[4]) <= 1.0 / 255 + tol, "gray at \(i) in \(label)")
            #expect(abs(op.alpha - row[5]) < tol, "alpha at \(i) in \(label)")
        }
    }
}

@Test("dark mirrors the ink and leaves geometry alone")
func darkMirrorsInk() {
    let resolved = resolvePreset(.searching, .large)
    var a = modeDraw(resolved.mode)(64, 1.25, resolved.opts)
    var b = a
    let light = splats(&a, dark: false, rMin: 0.3)
    let dark = splats(&b, dark: true, rMin: 0.3)

    #expect(light.count == dark.count)
    for (l, d) in zip(light, dark) {
        #expect(l.x == d.x)
        #expect(l.y == d.y)
        #expect(l.r == d.r)
        #expect(l.alpha == d.alpha)
        #expect(abs((l.gray + d.gray) - 1) <= 1.0 / 255 + tol)
    }
}
