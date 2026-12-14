import SwiftUI

/// Compact optical object for dense working views. No repeated rendering or
/// live metric simulation; the icon labels the module, not a finding.
struct SleekModuleEmblem: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.sleekDomainTheme) private var domain
    let symbol: String
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(LinearGradient(stops: [
                    .init(color: Color(red: 0.82, green: 0.90, blue: 0.99), location: 0),
                    .init(color: Color(red: 0.28, green: 0.39, blue: 0.55), location: 0.48),
                    .init(color: Color(red: 0.56, green: 0.69, blue: 0.86), location: 1)
                ], startPoint: .topLeading, endPoint: .bottomTrailing))
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(LinearGradient(colors: [OrbitPalette.sidebar(scheme), OrbitPalette.canvas(scheme)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .padding(1.5)
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(RadialGradient(colors: [domain.accent(for: scheme).opacity(0.20), .clear], center: .topLeading, startRadius: 0, endRadius: 36))
                .padding(1.5)
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(LinearGradient(colors: [domain.accent(for: scheme), domain.accent(for: scheme).opacity(0.75)], startPoint: .topLeading, endPoint: .bottomTrailing))
        }
        .frame(width: 42, height: 42)
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}
