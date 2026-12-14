// Canonical Orbit Click 1.5.2 components. MIT attribution in docs/ORBIT-MIDNIGHT-REFERENCE-LICENSE.txt.
import SwiftUI

private struct SleekDomainThemeKey: EnvironmentKey {
    static let defaultValue: ModuleTheme = .smartScan
}
extension EnvironmentValues {
    var sleekDomainTheme: ModuleTheme {
        get { self[SleekDomainThemeKey.self] }
        set { self[SleekDomainThemeKey.self] = newValue }
    }
}

// Orbit Midnight · native SwiftUI, macOS 14+. Glass is confined to the visible settings window.
struct OrbitWindowBackdrop: View {
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        ZStack {
            OrbitPalette.canvas(scheme)
            RadialGradient(colors: [OrbitPalette.accent(scheme).opacity(scheme == .dark ? 0.18 : 0.13), .clear],
                           center: .topTrailing, startRadius: 10, endRadius: 520)
            RadialGradient(colors: [Color(red: 0.22, green: 0.27, blue: 0.51).opacity(scheme == .dark ? 0.24 : 0.07), .clear],
                           center: .bottomLeading, startRadius: 0, endRadius: 480)
            LinearGradient(colors: [.clear, OrbitPalette.sidebar(scheme).opacity(0.38)],
                           startPoint: .top, endPoint: .bottomLeading)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

struct OrbitGlassSurface: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.sleekDomainTheme) private var domain
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    var radius: CGFloat = 18
    var material = false
    var selected = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        ZStack {
            if material && !reduceTransparency {
                shape.fill(.regularMaterial)
            } else {
                shape.fill(OrbitPalette.panel(scheme))
            }
            shape.fill(LinearGradient(colors: [
                domain.accent(for: scheme).opacity(selected ? 0.21 : (material ? 0.10 : 0.035)),
                OrbitPalette.canvas(scheme).opacity(material ? 0.58 : 0.13)
            ], startPoint: .topLeading, endPoint: .bottomTrailing))
            if material || selected {
                shape.fill(RadialGradient(colors: [
                    Color.white.opacity(scheme == .dark ? 0.095 : 0.32), .clear
                ], center: .topLeading, startRadius: 0, endRadius: 220))
                shape.inset(by: 1).strokeBorder(
                    LinearGradient(colors: [Color.white.opacity(scheme == .dark ? 0.12 : 0.65), .clear, Color.black.opacity(0.07)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
            }
            shape.strokeBorder(LinearGradient(stops: [
                .init(color: selected ? domain.accent(for: scheme).opacity(0.88) : OrbitPalette.edge(scheme).opacity(0.95), location: 0),
                .init(color: OrbitPalette.edge(scheme).opacity(0.42), location: 0.46),
                .init(color: OrbitPalette.edge(scheme).opacity(0.22), location: 0.70),
                .init(color: domain.accent(for: scheme).opacity(selected ? 0.38 : 0.19), location: 1)
            ], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
        }
        .shadow(color: Color.black.opacity(material && scheme == .dark ? 0.20 : 0), radius: material ? 9 : 0, x: 0, y: 4)
        .accessibilityHidden(true)
    }
}

struct OrbitPanel<Content: View>: View {
    @Environment(\.colorScheme) private var scheme
    let title: String
    let symbol: String
    let content: Content

    init(_ title: String, symbol: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.symbol = symbol
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                OrbitModuleIcon(symbol: symbol, size: 38)
                Text(title).font(.system(size: 17, weight: .semibold))
                Spacer()
            }
            Rectangle()
                .fill(LinearGradient(colors: [OrbitPalette.edge(scheme), OrbitPalette.edge(scheme).opacity(0.14)],
                                     startPoint: .leading, endPoint: .trailing))
                .frame(height: 1)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 17) { content }
                .font(.system(size: 14))
                .toggleStyle(.switch)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(OrbitGlassSurface(radius: 21))
    }
}

struct OrbitModuleIcon: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.sleekDomainTheme) private var domain
    let symbol: String
    let size: CGFloat
    var body: some View {
        ZStack {
            OrbitGlassSurface(radius: size * 0.29, selected: size >= 34)
            if size >= 44 {
                RoundedRectangle(cornerRadius: size * 0.24, style: .continuous)
                    .fill(LinearGradient(colors: [Color.white.opacity(0.12), .clear, Color.black.opacity(0.10)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                    .padding(2)
            }
            Image(systemName: symbol)
                .font(.system(size: size * 0.47, weight: .medium))
                .foregroundStyle(LinearGradient(colors: [domain.accent(for: scheme), domain.accent(for: scheme).opacity(0.72)],
                                                startPoint: .topLeading, endPoint: .bottomTrailing))
                .shadow(color: Color.black.opacity(size >= 44 && scheme == .dark ? 0.35 : 0), radius: 1, x: 0, y: 1)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

struct OrbitActionStyle: ButtonStyle {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.sleekDomainTheme) private var domain
    let prominent: Bool
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(prominent ? (scheme == .dark ? Color(red: 0.045, green: 0.08, blue: 0.14) : .white) : Color.primary)
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .background {
                if prominent {
                    Capsule().fill(LinearGradient(colors: [domain.accent(for: scheme), domain.accent(for: scheme).opacity(0.77)], startPoint: .top, endPoint: .bottom))
                } else {
                    Capsule().fill(OrbitPalette.panel(scheme))
                }
            }
            .overlay(Capsule().strokeBorder(OrbitPalette.edge(scheme), lineWidth: 1))
            .modifier(OrbitHoverFeedback(radius: 30, pressed: configuration.isPressed, strong: prominent))
    }
}

// Finite, interaction-driven feedback; no repeating animation or polling.
enum OrbitMotion {
    static let hover = Animation.easeOut(duration: 0.16)
    static let press = Animation.easeOut(duration: 0.10)
    static let page = Animation.timingCurve(0.22, 0.72, 0.24, 1.0, duration: 0.26)
    static let selection = Animation.spring(response: 0.29, dampingFraction: 0.88)
}

struct OrbitHoverFeedback: ViewModifier {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.sleekDomainTheme) private var domain
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isEnabled) private var enabled
    @State private var hovered = false
    let radius: CGFloat
    let pressed: Bool
    var strong = false

    func body(content: Content) -> some View {
        let active = hovered && enabled
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        content
            .overlay {
                shape.fill(LinearGradient(colors: [
                    Color.white.opacity(active ? (strong ? 0.17 : 0.09) : 0),
                    domain.accent(for: scheme).opacity(active ? 0.035 : 0)
                ], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            .overlay {
                shape.strokeBorder(domain.accent(for: scheme).opacity(active ? (strong ? 0.75 : 0.46) : 0), lineWidth: 1)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            .scaleEffect(reduceMotion ? 1 : (pressed ? 0.985 : 1))
            .opacity(pressed && enabled ? 0.86 : 1)
            .contentShape(shape)
            .onHover { inside in hovered = inside }
            .animation(reduceMotion ? nil : OrbitMotion.hover, value: active)
            .animation(reduceMotion ? nil : OrbitMotion.press, value: pressed)
    }
}

struct OrbitCardButtonStyle: ButtonStyle {
    let radius: CGFloat
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.modifier(OrbitHoverFeedback(radius: radius, pressed: configuration.isPressed))
    }
}

struct OrbitDeviceHalo: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.sleekDomainTheme) private var domain
    var body: some View {
        ZStack {
            Ellipse().fill(RadialGradient(colors: [domain.accent(for: scheme).opacity(0.26), .clear], center: .center, startRadius: 8, endRadius: 112))
            Ellipse().fill(Color.black.opacity(scheme == .dark ? 0.25 : 0.09))
                .frame(width: 88, height: 22)
                .blur(radius: 8)
                .frame(maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, 8)
            Ellipse().strokeBorder(domain.accent(for: scheme).opacity(0.24), lineWidth: 1)
                .rotationEffect(.degrees(-23))
            Ellipse().strokeBorder(domain.accent(for: scheme).opacity(0.13), lineWidth: 1)
                .padding(8).rotationEffect(.degrees(25))
        }
        .accessibilityHidden(true)
    }
}

enum OrbitPalette {
    static func canvas(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.047, green: 0.063, blue: 0.106) : Color(red: 0.94, green: 0.96, blue: 0.98)
    }
    static func sidebar(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.063, green: 0.094, blue: 0.149) : Color(red: 0.89, green: 0.92, blue: 0.96)
    }
    static func accent(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.655, green: 0.788, blue: 0.965) : Color(red: 0.18, green: 0.35, blue: 0.57)
    }
    static func panel(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.09, green: 0.13, blue: 0.19) : Color(red: 0.98, green: 0.985, blue: 0.995)
    }
    static func edge(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.65, green: 0.79, blue: 0.96).opacity(0.27) : Color(red: 0.24, green: 0.39, blue: 0.57).opacity(0.25)
    }

}
