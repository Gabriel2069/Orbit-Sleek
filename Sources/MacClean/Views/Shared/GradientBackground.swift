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

public enum ModuleTheme {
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
    // White-label existing controls retain strong contrast.
    public var buttonColors: [Color] {
        [Color(red: 0.15, green: 0.30, blue: 0.50), Color(red: 0.24, green: 0.40, blue: 0.61)]
    }
    public var accentColor: Color {
        Color(light: OrbitPalette.accent(.light), dark: OrbitPalette.accent(.dark))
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
        }
    }
}
