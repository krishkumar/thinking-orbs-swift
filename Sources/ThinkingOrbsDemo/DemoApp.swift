// A runnable gallery of every shipped indicator: `swift run ThinkingOrbsDemo`
// on macOS, or drop `Gallery.swift` into any iOS target.

#if os(macOS)
import AppKit
import SwiftUI
import ThinkingOrbsPreviews

@main
struct ThinkingOrbsDemoApp: App {
    init() {
        // launched from the command line rather than an .app bundle, so
        // claim a dock icon and focus the window ourselves
        NSApplication.shared.setActivationPolicy(.regular)
        DispatchQueue.main.async {
            NSApplication.shared.activate(ignoringOtherApps: true)
            NSApplication.shared.windows.first?.makeKeyAndOrderFront(nil)
        }
    }

    var body: some Scene {
        WindowGroup("Thinking Orbs") {
            Gallery()
                .frame(minWidth: 720, minHeight: 560)
        }
    }
}
#endif
