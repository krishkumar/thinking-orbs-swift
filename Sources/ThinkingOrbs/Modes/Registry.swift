// Mode key → frame builder. The modes only ever produce dots; z-sorting,
// ink mirroring and the actual fills live in Core's painter, so the
// geometry stays testable without a graphics context.

/// Builds one frame's dots for a mode, at point `size` and clock `t`.
typealias ModeDraw = (Double, Double, ModeOpts) -> [Dot]

func modeDraw(_ mode: ModeKey) -> ModeDraw {
    switch mode {
    case .orbits: return drawOrbits
    case .globe: return drawGlobe
    case .rubik: return drawRubik
    case .wave: return drawWave
    case .ribbon: return drawRibbon
    case .morph: return drawMorph
    }
}
