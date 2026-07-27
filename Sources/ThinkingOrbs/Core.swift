// Shared primitives for the dotted 3D thought-orbs. Ported from inkform
// (PlotterLab's HalftoneSphere lineage): honestly 3D — rotated,
// depth-shaded, z-sorted. Depth is carried by dot size and ink weight
// alone. Plain filled circles only: no blurs, no shaders, so every mode
// renders identically on every Apple platform.

import CoreGraphics
import Foundation
import SwiftUI

struct Dot {
    var x: Double
    var y: Double
    var z: Double
    var r: Double
    /// Ink value: 0 = darkest ink on paper. Mirrored on dark themes.
    var white: Double
    var a: Double = 1
}

/// Projects a model-space point to (screen x, screen y, depth).
typealias Projector = (Double, Double, Double) -> (Double, Double, Double)

/// Deterministic hash in [0, 1).
@inline(__always)
func hashD(_ a: Double, _ b: Double) -> Double {
    let h = sin(a * 12.9898 + b * 78.233) * 43758.5453
    return h - h.rounded(.down)
}

/// Stable directions on a unit sphere (Fibonacci lattice).
@inline(__always)
func fibDir(_ i: Int, _ n: Int) -> (Double, Double, Double) {
    let golden = Double.pi * (3 - 5.0.squareRoot())
    let y = 1 - (2 * (Double(i) + 0.5)) / Double(n)
    let rad = (1 - y * y).squareRoot()
    let a = Double(i) * golden
    return (rad * cos(a), y, rad * sin(a))
}

/// Shortest signed angular distance, wrapped to (-π, π].
@inline(__always)
func angleDelta(_ a: Double, _ b: Double) -> Double {
    atan2(sin(a - b), cos(a - b))
}

/// Shared spin + tilt + orthographic projection.
func makeProj(yaw: Double, tilt: Double, cx: Double, cy: Double, scale: Double) -> Projector {
    let st = sin(tilt)
    let ct = cos(tilt)
    let sy = sin(yaw)
    let cyw = cos(yaw)
    return { x, y, z in
        let x1 = x * cyw + z * sy
        let z1 = -x * sy + z * cyw
        let y1 = y * ct - z1 * st
        let z2 = y * st + z1 * ct
        return (cx + x1 * scale, cy - y1 * scale, z2)
    }
}

/// One resolved paint operation: a filled grey circle, in draw order.
struct Splat: Equatable {
    var x: Double
    var y: Double
    var r: Double
    /// 8-bit-quantised grey in [0, 1].
    var gray: Double
    var alpha: Double
}

/**
 Resolve dots to draw operations: z-sort far→near, matte grayscale. On dark
 substrates the ink value is mirrored (1 - white) so near dots read bright —
 the same depth language on an inverted substrate.
 */
func splats(_ dots: inout [Dot], dark: Bool, rMin: Double) -> [Splat] {
    dots.sort { $0.z < $1.z }
    var out: [Splat] = []
    out.reserveCapacity(dots.count)
    for d in dots {
        let alpha = d.a
        if alpha < 0.02 { continue }
        let w = min(1, max(0, d.white))
        // quantised to 8-bit like the canvas original, so the two ports
        // put the same grey on screen
        let g = ((dark ? 1 - w : w) * 255).rounded() / 255
        out.append(Splat(x: d.x, y: d.y, r: max(rMin, d.r), gray: g, alpha: alpha))
    }
    return out
}

/// Painter: fills the resolved splats into a SwiftUI `GraphicsContext`.
func paint(_ context: GraphicsContext, _ dots: inout [Dot], dark: Bool, rMin: Double) {
    for s in splats(&dots, dark: dark, rMin: rMin) {
        let rect = CGRect(x: s.x - s.r, y: s.y - s.r, width: s.r * 2, height: s.r * 2)
        context.fill(Path(ellipseIn: rect), with: .color(Color(white: s.gray, opacity: s.alpha)))
    }
}

/**
 Dot radii were tuned for a 300pt frame; sub-linear scaling keeps small
 spinners legible. Lower pow = radii shrink less with size.
 */
@inline(__always)
func radiusScale(_ size: Double, _ pow0: Double) -> Double {
    pow(size / 300, pow0)
}
