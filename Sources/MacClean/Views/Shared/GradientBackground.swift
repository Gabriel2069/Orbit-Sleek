import SwiftUI
import AppKit

extension Color {
    /// A color that resolves to `light` or `dark` based on the active
    /// appearance, so the same value renders correctly in both Light and Dark
    /// without threading `colorScheme` through every view.
    init(light: Color, dark: Color) {
        self = Color(nsColor: NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
                ? NSColor(dark) : NSColor(light)
        })
    }
}

/// Neutral background used when "Remove background colors" is enabled in
/// Settings, replacing per-module themed gradients. Light-grey in Light mode,
/// near-black in Dark.
private let neutralGradient = LinearGradient(
    colors: [
        Color(light: Color(red: 0.95, green: 0.95, blue: 0.96), dark: Color(red: 0.12, green: 0.12, blue: 0.14)),
        Color(light: Color(red: 0.92, green: 0.92, blue: 0.94), dark: Color(red: 0.16, green: 0.16, blue: 0.18)),
    ],
    startPoint: .topLeading,
    endPoint: .bottomTrailing
)

public enum ModuleTheme: Sendable {
    case smartScan
    case cleanup
    case protection
    case performance
    case applications
    case files
    case settings

    public var gradient: LinearGradient {
        LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    public var buttonGradient: LinearGradient {
        LinearGradient(colors: buttonColors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    public var colors: [Color] {
        [Color(light: OrbitPalette.canvas(.light), dark: OrbitPalette.canvas(.dark)),
         Color(light: OrbitPalette.sidebar(.light), dark: OrbitPalette.sidebar(.dark))]
    }
    func accent(for scheme: ColorScheme) -> Color {
        switch self {
        case .smartScan, .settings: OrbitPalette.accent(scheme)
        case .cleanup: scheme == .dark ? Color(red: 0.37, green: 0.82, blue: 0.96) : Color(red: 0.04, green: 0.43, blue: 0.59)
        case .protection: scheme == .dark ? Color(red: 0.80, green: 0.70, blue: 1.0) : Color(red: 0.45, green: 0.27, blue: 0.68)
        case .performance: scheme == .dark ? Color(red: 0.35, green: 0.88, blue: 0.72) : Color(red: 0.04, green: 0.46, blue: 0.37)
        case .applications: scheme == .dark ? Color(red: 1.0, green: 0.72, blue: 0.45) : Color(red: 0.61, green: 0.32, blue: 0.12)
        case .files: scheme == .dark ? Color(red: 0.65, green: 0.71, blue: 1.0) : Color(red: 0.34, green: 0.39, blue: 0.73)
        }
    }
    public var buttonColors: [Color] {
        switch self {
        case .smartScan, .settings: [Color(red: 0.15, green: 0.30, blue: 0.50), Color(red: 0.24, green: 0.40, blue: 0.61)]
        default: [accent(for: .light).opacity(0.95), accent(for: .light)]
        }
    }
    public var accentColor: Color {
        Color(light: accent(for: .light), dark: accent(for: .dark))
    }
}

public struct GradientBackgroundView: View {
    let theme: ModuleTheme
    @AppStorage("removeBackgroundColors") private var removeBackgroundColors = false

    public init(theme: ModuleTheme) {
        self.theme = theme
    }

    public var body: some View {
        if removeBackgroundColors {
            neutralGradient
        } else {
            OrbitWindowBackdrop()
                .overlay {
                    RadialGradient(colors: [theme.accentColor.opacity(0.13), .clear],
                                   center: .topTrailing, startRadius: 20, endRadius: 580)
                        .allowsHitTesting(false).accessibilityHidden(true)
                }
        }
    }
}
