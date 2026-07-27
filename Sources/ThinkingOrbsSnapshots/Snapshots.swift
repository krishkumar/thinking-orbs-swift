// Renders every preview scene to a PNG — the screenshots in Screenshots/
// come from here, so they can never drift from what the canvas shows.
//
//   swift run ThinkingOrbsSnapshots [output-dir] [scale]
//
// Each scene is pinned to a fixed instant of its animation, so re-running
// this reproduces the same images rather than churning the PNGs on every
// commit. Pass `live` as the scale-following argument to capture the
// running clock instead.

#if os(macOS)
import AppKit
import SwiftUI
import ThinkingOrbsPreviews

@available(macOS 14.0, *)
@main
@MainActor
struct Snapshots {
    static func main() throws {
        let args = CommandLine.arguments
        let dir = URL(fileURLWithPath: args.count > 1 ? args[1] : "Screenshots")
        let scale = args.count > 2 ? (Double(args[2]) ?? 2) : 2
        let live = args.contains("live")

        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)

        for scene in OrbPreviewScene.allCases {
            let view = scene.content(phase: live ? nil : scene.snapshotPhase)
                .environment(\.colorScheme, scene.colorScheme)
                .frame(width: scene.size.width, height: scene.size.height)

            let renderer = ImageRenderer(content: view)
            renderer.scale = scale
            renderer.isOpaque = true

            guard let png = renderer.nsImage.flatMap(pngData) else {
                throw Failure("could not render \(scene.rawValue)")
            }
            let url = dir.appendingPathComponent("\(scene.rawValue).png")
            try png.write(to: url)
            let px = Int(scene.size.width * scale)
            print("\(url.path)  \(px)×\(Int(scene.size.height * scale))")
        }
    }

    private static func pngData(_ image: NSImage) -> Data? {
        guard let tiff = image.tiffRepresentation,
              let rep = NSBitmapImageRep(data: tiff) else { return nil }
        return rep.representation(using: NSBitmapImageRep.FileType.png, properties: [:])
    }
}

private struct Failure: Error, CustomStringConvertible {
    let description: String
    init(_ description: String) { self.description = description }
}
#else
@main
struct Snapshots {
    static func main() {
        print("ThinkingOrbsSnapshots needs macOS (ImageRenderer + AppKit).")
    }
}
#endif
