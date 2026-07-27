// Every state, at both sizes, on both substrates — with the live controls
// the web demo has (speed, pause, theme).
//
// macOS and iOS only: Slider, segmented Picker and switch-style Toggle
// don't exist on tvOS or watchOS. The static scenes carry those
// platforms; see CardsSheet for the same layout without the controls.

#if os(macOS) || os(iOS)
import SwiftUI
import ThinkingOrbs

@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, *)
public struct Gallery: View {
    @State private var speed: Double = 1
    @State private var paused = false
    @State private var theme: OrbTheme = .light

    private var isDark: Bool { theme == .dark }

    public init() {}

    public var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 200), spacing: 16)], spacing: 16) {
                    ForEach(OrbState.allCases, id: \.self) { state in
                        card(state)
                    }
                }
                .padding(20)
            }
            .background(isDark ? Color(white: 0.06) : Color(white: 0.97))
        }
    }

    private var header: some View {
        HStack(spacing: 20) {
            Text("thinking-orbs")
                .font(.system(.headline, design: .monospaced))

            Spacer()

            Picker("Theme", selection: $theme) {
                Text("Light").tag(OrbTheme.light)
                Text("Dark").tag(OrbTheme.dark)
            }
            .pickerStyle(.segmented)
            .frame(width: 160)

            HStack(spacing: 8) {
                Text("Speed")
                    .font(.caption)
                Slider(value: $speed, in: 0.25...3)
                    .frame(width: 140)
                Text(String(format: "%.2f×", speed))
                    .font(.system(.caption, design: .monospaced))
                    .frame(width: 44, alignment: .leading)
            }

            Toggle("Paused", isOn: $paused)
                .toggleStyle(.switch)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }

    private func card(_ state: OrbState) -> some View {
        OrbCard(state, theme: theme, speed: speed, paused: paused)
    }
}
#endif
