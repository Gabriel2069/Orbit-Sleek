import SwiftUI

/// A deliberately static instrument at rest. Only actual measurements animate.
/// Nil means unavailable and never masquerades as a zero reading.
struct SleekProgressDial: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.sleekDomainTheme) private var domain
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let fraction: Double?
    var size: CGFloat = 172

    private var value: Double? {
        guard let fraction, fraction.isFinite, (0...1).contains(fraction) else { return nil }
        return fraction
    }
    private var reading: String {
        value.map { $0.formatted(.percent.precision(.fractionLength(0))) } ?? "N/A"
    }
    var body: some View {
        let accent = domain.accent(for: scheme)
        ZStack {
            Circle().fill(RadialGradient(colors: [
                accent.opacity(0.15), OrbitPalette.panel(scheme)
            ], center: .topLeading, startRadius: 0, endRadius: size))
            Circle().strokeBorder(OrbitPalette.edge(scheme), lineWidth: 1)
            ForEach(0..<32, id: \.self) { tick in
                Capsule()
                    .fill(accent.opacity(tick.isMultiple(of: 4) ? 0.52 : 0.16))
                    .frame(width: max(1, size * 0.009),
                           height: size * (tick.isMultiple(of: 4) ? 0.043 : 0.025))
                    .offset(y: -size * 0.435)
                    .rotationEffect(.degrees(Double(tick) * 360 / 32))
            }
            Circle()
                .stroke(accent.opacity(0.13), lineWidth: size * 0.065)
                .padding(size * 0.13)
            if let value {
                Circle()
                    .trim(from: 0, to: value)
                    .stroke(AngularGradient(colors: [
                        accent.opacity(0.50), accent, accent.opacity(0.85)
                    ], center: .center, startAngle: .zero, endAngle: .degrees(360)),
                            style: StrokeStyle(lineWidth: size * 0.065, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .padding(size * 0.13)
                    .animation(reduceMotion ? nil : .easeOut(duration: 0.38), value: value)
            }
            Text(reading)
                .font(.system(size: size * 0.225, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .contentTransition(.numericText())
                .animation(reduceMotion ? nil : OrbitMotion.page, value: reading)
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.65)
                .padding(size * 0.19)
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(reading))
    }
}

/// An arrival animation for a real operation outcome. Never loops.
struct SleekOutcomeEmblem: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.moduleIsSelected) private var visible
    @State private var revealed = false
    let symbol: String
    let tint: Color

    var body: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [tint.opacity(0.22), .clear],
                                     center: .center, startRadius: 4, endRadius: 78))
            Circle().strokeBorder(tint.opacity(0.18), lineWidth: 1).padding(9)
            Circle().strokeBorder(tint.opacity(0.30), lineWidth: 1).padding(18)
            Image(systemName: symbol)
                .font(.system(size: 65, weight: .medium))
                .foregroundStyle(tint)
                .symbolRenderingMode(.hierarchical)
        }
        .frame(width: 152, height: 152)
        .scaleEffect(reduceMotion || revealed ? 1 : 0.78)
        .opacity(reduceMotion || revealed ? 1 : 0.45)
        .task(id: visible) {
            revealed = false
            guard visible else { return }
            await Task.yield()
            guard !Task.isCancelled else { return }
            withAnimation(reduceMotion ? nil : .spring(response: 0.55, dampingFraction: 0.72)) {
                revealed = true
            }
        }
        .accessibilityHidden(true)
    }
}
