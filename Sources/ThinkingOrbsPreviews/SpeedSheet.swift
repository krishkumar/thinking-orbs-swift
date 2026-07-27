// `speed` multiplies the preset's baked speed; the tuning is the 1× row.
// Live-only — this is the one scene a still can't say anything about.

import SwiftUI
import ThinkingOrbs

@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, *)
public struct SpeedSheet: View {
    public init() {}

    public var body: some View {
        HStack(spacing: 36) {
            ForEach([0.5, 1.0, 2.0], id: \.self) { speed in
                VStack(spacing: 10) {
                    ThinkingOrb(.working, size: .large, speed: speed)
                    Text(String(format: "%.1f×", speed))
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(.secondary)
                }
            }
            VStack(spacing: 10) {
                ThinkingOrb(.working, size: .large, paused: true)
                Text("paused")
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundColor(.secondary)
            }
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
    }
}
