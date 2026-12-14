import SwiftUI

// Approved Sleek symbol, traced from branding/orbit-sleek/symbol.svg.
struct SleekBrandMark: View {
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        Canvas { context, size in
            let side = min(size.width, size.height)
            let transform = CGAffineTransform(scaleX: side / 100, y: side / 100)
            var p = Path()
            p.move(to: CGPoint(x: 59, y: 25))
            p.addLine(to: CGPoint(x: 27, y: 25))
            p.addQuadCurve(to: CGPoint(x: 18, y: 34), control: CGPoint(x: 18, y: 25))
            p.addLine(to: CGPoint(x: 18, y: 46))
            p.move(to: CGPoint(x: 23, y: 75))
            p.addQuadCurve(to: CGPoint(x: 31, y: 79), control: CGPoint(x: 25, y: 79))
            p.addLine(to: CGPoint(x: 73, y: 79))
            p.addQuadCurve(to: CGPoint(x: 82, y: 70), control: CGPoint(x: 82, y: 79))
            p.addLine(to: CGPoint(x: 82, y: 57))
            p.move(to: CGPoint(x: 50, y: 79))
            p.addLine(to: CGPoint(x: 50, y: 90))
            p.move(to: CGPoint(x: 36, y: 90))
            p.addLine(to: CGPoint(x: 64, y: 90))
            p.move(to: CGPoint(x: 10, y: 54))
            p.addCurve(to: CGPoint(x: 16, y: 65), control1: CGPoint(x: 4, y: 61), control2: CGPoint(x: 6, y: 65))
            p.addCurve(to: CGPoint(x: 89, y: 37), control1: CGPoint(x: 37, y: 65), control2: CGPoint(x: 71, y: 51))
            var spark = Path()
            spark.move(to: CGPoint(x: 81, y: 7))
            spark.addCurve(to: CGPoint(x: 94, y: 20), control1: CGPoint(x: 83, y: 14.5), control2: CGPoint(x: 86.5, y: 18))
            spark.addCurve(to: CGPoint(x: 81, y: 33), control1: CGPoint(x: 86.5, y: 22), control2: CGPoint(x: 83, y: 25.5))
            spark.addCurve(to: CGPoint(x: 68, y: 20), control1: CGPoint(x: 79, y: 25.5), control2: CGPoint(x: 75.5, y: 22))
            spark.addCurve(to: CGPoint(x: 81, y: 7), control1: CGPoint(x: 75.5, y: 18), control2: CGPoint(x: 79, y: 14.5))
            spark.closeSubpath()
            let tint = OrbitPalette.accent(scheme)
            context.stroke(p.applying(transform), with: .color(tint), style: StrokeStyle(lineWidth: side * 0.085, lineCap: .round, lineJoin: .round))
            context.fill(spark.applying(transform), with: .color(tint))
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

extension ModuleTheme {
    var orbitSymbol: String {
        switch self {
        case .smartScan: "sparkle.magnifyingglass"
        case .cleanup: "trash"
        case .protection: "lock.shield"
        case .performance: "gauge.with.dots.needle.67percent"
        case .applications: "square.grid.2x2"
        case .files: "externaldrive"
        case .settings: "gearshape"
        }
    }
}

// Static module artwork; not a live reading or fabricated scan result.
struct SleekOpticalArtwork: View {
    @Environment(\.colorScheme) private var scheme
    let theme: ModuleTheme

    private var metal: LinearGradient {
        LinearGradient(stops: [
            .init(color: Color(red: 0.92, green: 0.96, blue: 1), location: 0),
            .init(color: Color(red: 0.48, green: 0.60, blue: 0.76), location: 0.27),
            .init(color: Color(red: 0.18, green: 0.25, blue: 0.38), location: 0.55),
            .init(color: Color(red: 0.60, green: 0.73, blue: 0.88), location: 0.82),
            .init(color: Color(red: 0.27, green: 0.35, blue: 0.49), location: 1)
        ], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    var body: some View {
        ZStack {
            OrbitDeviceHalo().frame(width: 194, height: 126)
            if theme == .smartScan { monitor } else { opticalPlate }
        }
        .frame(width: 206, height: 154)
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
    private var monitor: some View {
        VStack(spacing: 0) {
            ZStack {
                RoundedRectangle(cornerRadius: 13).fill(metal)
                RoundedRectangle(cornerRadius: 10)
                    .fill(LinearGradient(colors: [Color(red: 0.23, green: 0.32, blue: 0.45), Color(red: 0.045, green: 0.065, blue: 0.11)], startPoint: .topLeading, endPoint: .bottomTrailing)).padding(3)
                RoundedRectangle(cornerRadius: 10).strokeBorder(Color.white.opacity(0.32), lineWidth: 1).padding(3)
                VStack(spacing: 7) {
                    ZStack {
                        Circle().fill(Color.white.opacity(0.06))
                        Circle().strokeBorder(Color(red: 0.655, green: 0.788, blue: 0.965).opacity(0.4), lineWidth: 1)
                        Image(systemName: "sparkle.magnifyingglass").font(.system(size: 29, weight: .medium))
                            .foregroundStyle(Color(red: 0.79, green: 0.87, blue: 0.99))
                    }.frame(width: 57, height: 57)
                    Capsule().fill(Color.white.opacity(0.17)).frame(width: 44, height: 3)
                }
            }.frame(width: 151, height: 101)
            TrapezoidStand().fill(metal).frame(width: 36, height: 13)
            Capsule().fill(metal).frame(width: 66, height: 5)
        }.shadow(color: .black.opacity(0.22), radius: 9, x: 0, y: 6)
    }
    private var opticalPlate: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24).fill(metal)
            RoundedRectangle(cornerRadius: 21).fill(LinearGradient(colors: [OrbitPalette.sidebar(scheme), OrbitPalette.canvas(scheme)], startPoint: .topLeading, endPoint: .bottomTrailing)).padding(4)
            RoundedRectangle(cornerRadius: 21).strokeBorder(Color.white.opacity(0.26), lineWidth: 1).padding(4)
            Circle().fill(RadialGradient(colors: [OrbitPalette.accent(scheme).opacity(0.20), .clear], center: .center, startRadius: 3, endRadius: 64))
            Image(systemName: theme.orbitSymbol).font(.system(size: 48, weight: .light))
                .foregroundStyle(LinearGradient(colors: [OrbitPalette.accent(scheme), OrbitPalette.accent(scheme).opacity(0.65)], startPoint: .topLeading, endPoint: .bottomTrailing))
        }.frame(width: 108, height: 108).rotationEffect(.degrees(-6))
            .shadow(color: .black.opacity(0.24), radius: 9, x: 0, y: 6)
    }
}
private struct TrapezoidStand: Shape {
    func path(in rect: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: rect.width * 0.22, y: 0))
            p.addLine(to: CGPoint(x: rect.width * 0.78, y: 0))
            p.addLine(to: CGPoint(x: rect.width, y: rect.height))
            p.addLine(to: CGPoint(x: 0, y: rect.height))
            p.closeSubpath()
        }
    }
}
struct SleekScanHero: View {
    let title: String
    let subtitle: String
    let theme: ModuleTheme
    let actionTitle: String
    let action: () -> Void
    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: 16) {
                copy
                Spacer(minLength: 0)
                SleekOpticalArtwork(theme: theme)
            }
            VStack(alignment: .leading, spacing: 10) {
                SleekOpticalArtwork(theme: theme).frame(maxWidth: .infinity)
                copy
            }
        }.padding(22).frame(maxWidth: 660, alignment: .leading)
            .background(OrbitGlassSurface(radius: 25, material: true))
    }
    private var copy: some View {
        VStack(alignment: .leading, spacing: 12) {
            OrbitModuleIcon(symbol: theme.orbitSymbol, size: 38)
            Text(title).font(.system(size: 28, weight: .semibold)).fixedSize(horizontal: false, vertical: true)
            Text(subtitle).font(.system(size: 13)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            Button(action: action) { Label(actionTitle, systemImage: "magnifyingglass") }
                .buttonStyle(OrbitActionStyle(prominent: true))
        }.frame(minWidth: 205, maxWidth: .infinity, alignment: .leading)
    }
}
