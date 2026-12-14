import SwiftUI

// Approved Sleek symbol, traced from branding/orbit-sleek/symbol.svg.
struct SleekBrandMark: View {
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        Canvas { context, size in
            let side = min(size.width, size.height)
            let transform = CGAffineTransform(scaleX: side / 100, y: side / 100)
            var p = Path()
            p.move(to: CGPoint(x: 13, y: 56))
            p.addLine(to: CGPoint(x: 13, y: 31))
            p.addQuadCurve(to: CGPoint(x: 27, y: 17), control: CGPoint(x: 13, y: 17))
            p.addLine(to: CGPoint(x: 55, y: 17))
            p.move(to: CGPoint(x: 87, y: 40))
            p.addLine(to: CGPoint(x: 87, y: 57))
            p.addQuadCurve(to: CGPoint(x: 73, y: 71), control: CGPoint(x: 87, y: 71))
            p.addLine(to: CGPoint(x: 27, y: 71))
            p.move(to: CGPoint(x: 50, y: 71)); p.addLine(to: CGPoint(x: 50, y: 87))
            p.move(to: CGPoint(x: 37, y: 87)); p.addLine(to: CGPoint(x: 63, y: 87))
            var spark = Path()
            spark.move(to: CGPoint(x: 78, y: 4))
            spark.addCurve(to: CGPoint(x: 91, y: 17), control1: CGPoint(x: 80.21, y: 12.45), control2: CGPoint(x: 82.55, y: 14.79))
            spark.addCurve(to: CGPoint(x: 78, y: 30), control1: CGPoint(x: 82.55, y: 19.21), control2: CGPoint(x: 80.21, y: 21.55))
            spark.addCurve(to: CGPoint(x: 65, y: 17), control1: CGPoint(x: 75.79, y: 21.55), control2: CGPoint(x: 73.45, y: 19.21))
            spark.addCurve(to: CGPoint(x: 78, y: 4), control1: CGPoint(x: 73.45, y: 14.79), control2: CGPoint(x: 75.79, y: 12.45))
            spark.closeSubpath()
            let gradient = GraphicsContext.Shading.linearGradient(
                Gradient(colors: [Color(red: 0.659, green: 0.820, blue: 1), Color(red: 0.239, green: 0.388, blue: 0.651)]),
                startPoint: .zero, endPoint: CGPoint(x: side, y: side))
            context.stroke(p.applying(transform), with: gradient, style: StrokeStyle(lineWidth: side * 0.12, lineCap: .round, lineJoin: .round))
            context.fill(spark.applying(transform), with: gradient)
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
    var magnification: CGFloat = 1
    var illuminated: Bool = false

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
            switch theme {
            case .smartScan: monitor
            case .cleanup: cleanupObject
            case .protection: privacyObject
            case .performance: performanceObject
            case .applications: applicationsObject
            case .files: storageObject
            case .settings: opticalPlate
            }
        }
        .frame(width: 206, height: 154)
        .scaleEffect(magnification)
        .frame(width: 206 * magnification, height: 154 * magnification)
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
    private var monitor: some View {
        ZStack {
            // Two thin optical orbits with a discrete highlight; illustration only.
            Ellipse().stroke(theme.accent(for: scheme).opacity(0.20), lineWidth: 0.7)
                .frame(width: 198, height: 67).rotationEffect(.degrees(-24))
            Ellipse().trim(from: 0.06, to: 0.40)
                .stroke(LinearGradient(colors: [.clear, theme.accent(for: scheme), .clear], startPoint: .leading, endPoint: .trailing),
                        style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
                .frame(width: 198, height: 67).rotationEffect(.degrees(illuminated ? -13 : -24))
            VStack(spacing: 0) {
                ZStack {
                    RoundedRectangle(cornerRadius: 13).fill(metal)
                    RoundedRectangle(cornerRadius: 10)
                        .fill(LinearGradient(colors: [Color(red: 0.23, green: 0.32, blue: 0.45),
                                                     Color(red: 0.045, green: 0.065, blue: 0.11)],
                                             startPoint: .topLeading, endPoint: .bottomTrailing)).padding(3)
                    RoundedRectangle(cornerRadius: 10).strokeBorder(Color.white.opacity(0.32), lineWidth: 1).padding(3)
                    HStack(spacing: 9) {
                        VStack(alignment: .leading, spacing: 5) {
                            ForEach(0..<3) { i in
                                HStack(spacing: 3) {
                                    Circle().fill(Color.white.opacity(i == 0 ? 0.65 : 0.22)).frame(width: 3, height: 3)
                                    Capsule().fill(Color.white.opacity(i == 0 ? 0.42 : 0.15)).frame(width: 17, height: 2)
                                }
                            }
                        }
                        ZStack {
                            Circle().fill(Color.white.opacity(0.07))
                            Circle().strokeBorder(Color.white.opacity(0.24), lineWidth: 0.8).padding(3)
                            Circle().trim(from: 0.04, to: 0.70)
                                .stroke(LinearGradient(colors: [Color(red: 0.40, green: 0.59, blue: 0.84), .white],
                                                       startPoint: .bottomLeading, endPoint: .topTrailing),
                                        style: StrokeStyle(lineWidth: 2.1, lineCap: .round))
                                .rotationEffect(.degrees(illuminated ? 25 : -70))
                                .padding(8)
                            Image(systemName: "sparkle.magnifyingglass")
                                .font(.system(size: 24, weight: .medium))
                                .foregroundStyle(Color(red: 0.79, green: 0.87, blue: 0.99))
                        }.frame(width: 60, height: 60)
                    }
                    RoundedRectangle(cornerRadius: 10)
                        .fill(LinearGradient(colors: [Color.white.opacity(illuminated ? 0.16 : 0.04), .clear, .clear],
                                             startPoint: .topLeading, endPoint: .bottomTrailing)).padding(3)
                }.frame(width: 151, height: 101)
                TrapezoidStand().fill(metal).frame(width: 36, height: 13)
                Capsule().fill(metal).frame(width: 66, height: 5)
            }.rotationEffect(.degrees(-4))
            floatingTile("sparkles", offset: CGSize(width: 77, height: -47))
            floatingTile("externaldrive", offset: CGSize(width: -77, height: 40))
        }
        .shadow(color: .black.opacity(0.22), radius: 9, x: 0, y: 6)
    }

    private func floatingTile(_ symbol: String, offset: CGSize) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8).fill(metal)
            RoundedRectangle(cornerRadius: 7).fill(face).padding(1.3)
            Image(systemName: symbol).font(.system(size: 13, weight: .medium))
                .foregroundStyle(theme.accent(for: scheme))
        }
        .frame(width: 30, height: 30)
        .rotationEffect(.degrees(offset.width > 0 ? 10 : -10))
        .offset(x: offset.width, y: offset.height + (illuminated ? -4 : 0))
    }
    // A family of static objects, not a set of identical pictogram tiles.
    private var face: LinearGradient {
        LinearGradient(colors: [OrbitPalette.sidebar(scheme), OrbitPalette.canvas(scheme)],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    private var cleanupObject: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 15).fill(metal).frame(width: 83, height: 81)
            RoundedRectangle(cornerRadius: 12).fill(face).frame(width: 77, height: 75)
            HStack(spacing: 12) {
                ForEach(0..<3) { _ in
                    Capsule().fill(theme.accent(for: scheme).opacity(0.56)).frame(width: 3, height: 38)
                }
            }
            Capsule().fill(metal).frame(width: 100, height: 13).offset(y: -43)
            Capsule().fill(metal).frame(width: 28, height: 9).offset(y: -52)
            Image(systemName: "sparkle").font(.system(size: 23, weight: .medium))
                .foregroundStyle(theme.accent(for: scheme)).offset(x: 57, y: -30)
        }.rotationEffect(.degrees(-9))
            .shadow(color: .black.opacity(0.22), radius: 8, x: 0, y: 5)
    }

    private var privacyObject: some View {
        ZStack {
            SleekShieldShape().fill(metal).frame(width: 106, height: 121)
            SleekShieldShape().fill(face).frame(width: 98, height: 112)
            SleekShieldShape().stroke(theme.accent(for: scheme).opacity(0.30), lineWidth: 1).frame(width: 91, height: 104)
            VStack(spacing: 0) {
                RoundedRectangle(cornerRadius: 10).stroke(metal, lineWidth: 5).frame(width: 27, height: 27)
                RoundedRectangle(cornerRadius: 7).fill(metal).frame(width: 39, height: 28).offset(y: -7)
            }.offset(y: 5)
            Circle().fill(OrbitPalette.canvas(scheme)).frame(width: 5, height: 5).offset(y: 15)
        }.rotationEffect(.degrees(-5))
            .shadow(color: .black.opacity(0.22), radius: 8, x: 0, y: 5)
    }

    private var performanceObject: some View {
        ZStack {
            Circle().fill(metal).frame(width: 119, height: 119)
            Circle().fill(face).frame(width: 111, height: 111)
            Circle().strokeBorder(theme.accent(for: scheme).opacity(0.26), lineWidth: 1).frame(width: 103, height: 103)
            ForEach(0..<9) { tick in
                Capsule().fill(theme.accent(for: scheme).opacity(tick.isMultiple(of: 2) ? 0.8 : 0.32))
                    .frame(width: 2, height: tick.isMultiple(of: 2) ? 9 : 5)
                    .offset(y: -42)
                    .rotationEffect(.degrees(-120 + Double(tick) * 30))
            }
            Capsule().fill(metal).frame(width: 4, height: 36)
                .offset(y: -15).rotationEffect(.degrees(37))
            Circle().fill(metal).frame(width: 11, height: 11)
            Image(systemName: "bolt.fill").font(.system(size: 12))
                .foregroundStyle(theme.accent(for: scheme)).offset(y: 27)
        }.shadow(color: .black.opacity(0.22), radius: 8, x: 0, y: 5)
    }

    private var applicationsObject: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 19).fill(metal).frame(width: 83, height: 89)
                .rotationEffect(.degrees(13)).offset(x: 29, y: -13)
            RoundedRectangle(cornerRadius: 17).fill(face).frame(width: 77, height: 83)
                .rotationEffect(.degrees(13)).offset(x: 29, y: -13)
            RoundedRectangle(cornerRadius: 20).fill(metal).frame(width: 96, height: 96)
                .rotationEffect(.degrees(-9)).offset(x: -14, y: 9)
            RoundedRectangle(cornerRadius: 17).fill(face).frame(width: 90, height: 90)
                .rotationEffect(.degrees(-9)).offset(x: -14, y: 9)
            VStack(spacing: 5) {
                ForEach(0..<2) { _ in
                    HStack(spacing: 5) {
                        ForEach(0..<2) { _ in
                            RoundedRectangle(cornerRadius: 5).fill(metal).frame(width: 20, height: 20)
                        }
                    }
                }
            }.rotationEffect(.degrees(-9)).offset(x: -14, y: 9)
        }.shadow(color: .black.opacity(0.22), radius: 8, x: 0, y: 5)
    }

    private var storageObject: some View {
        VStack(spacing: -9) {
            ForEach(0..<3) { index in
                ZStack(alignment: .trailing) {
                    RoundedRectangle(cornerRadius: 10).fill(metal).frame(width: 132, height: 38)
                    RoundedRectangle(cornerRadius: 8).fill(face).frame(width: 126, height: 32).padding(.trailing, 3)
                    HStack(spacing: 5) {
                        Capsule().fill(theme.accent(for: scheme).opacity(0.36)).frame(width: 28, height: 3)
                        Circle().fill(theme.accent(for: scheme)).frame(width: 4, height: 4)
                    }.padding(.trailing, 13)
                }.offset(x: CGFloat(index - 1) * 5)
            }
        }.rotationEffect(.degrees(-8))
            .shadow(color: .black.opacity(0.22), radius: 8, x: 0, y: 5)
    }

    private var opticalPlate: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24).fill(metal)
            RoundedRectangle(cornerRadius: 21).fill(LinearGradient(colors: [OrbitPalette.sidebar(scheme), OrbitPalette.canvas(scheme)], startPoint: .topLeading, endPoint: .bottomTrailing)).padding(4)
            RoundedRectangle(cornerRadius: 21).strokeBorder(Color.white.opacity(0.26), lineWidth: 1).padding(4)
            Circle().fill(RadialGradient(colors: [theme.accent(for: scheme).opacity(0.20), .clear], center: .center, startRadius: 3, endRadius: 64))
            Image(systemName: theme.orbitSymbol).font(.system(size: 48, weight: .light))
                .foregroundStyle(LinearGradient(colors: [theme.accent(for: scheme), theme.accent(for: scheme).opacity(0.65)], startPoint: .topLeading, endPoint: .bottomTrailing))
        }.frame(width: 108, height: 108).rotationEffect(.degrees(-6))
            .shadow(color: .black.opacity(0.24), radius: 9, x: 0, y: 6)
    }
}
private struct SleekShieldShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        return Path { p in
            p.move(to: CGPoint(x: w * 0.5, y: 0))
            p.addQuadCurve(to: CGPoint(x: w * 0.96, y: h * 0.18), control: CGPoint(x: w * 0.7, y: h * 0.14))
            p.addLine(to: CGPoint(x: w * 0.91, y: h * 0.57))
            p.addQuadCurve(to: CGPoint(x: w * 0.5, y: h), control: CGPoint(x: w * 0.87, y: h * 0.82))
            p.addQuadCurve(to: CGPoint(x: w * 0.09, y: h * 0.57), control: CGPoint(x: w * 0.13, y: h * 0.82))
            p.addLine(to: CGPoint(x: w * 0.04, y: h * 0.18))
            p.addQuadCurve(to: CGPoint(x: w * 0.5, y: 0), control: CGPoint(x: w * 0.30, y: h * 0.14))
            p.closeSubpath()
        }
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
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.moduleIsSelected) private var visible
    @Environment(\.sleekViewport) private var viewport
    @State private var hovered = false
    @State private var revealed = false
    let title: String
    let subtitle: String
    let theme: ModuleTheme
    let actionTitle: String
    let action: () -> Void

    private var wideScale: CGFloat {
        min(2.65, max(1.25, (viewport.width - 110) / 450))
    }
    private var wide: Bool { viewport.width >= 880 }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: wide ? 42 : 20) {
                copy
                artwork(scale: wideScale)
            }
            VStack(alignment: .leading, spacing: 20) {
                artwork(scale: min(1.85, max(1.15, (viewport.width - 140) / 300))).frame(maxWidth: .infinity)
                copy
            }
        }
        .padding(wide ? 38 : 26)
        .frame(maxWidth: .infinity, minHeight: wide ? min(580, max(300, viewport.height * 0.55)) : nil, alignment: .leading)
        .background {
            ZStack {
                OrbitGlassSurface(radius: 30, material: true)
                RoundedRectangle(cornerRadius: 30)
                    .fill(RadialGradient(colors: [
                        theme.accent(for: scheme).opacity(hovered ? 0.24 : 0.14), .clear
                    ], center: .trailing, startRadius: 12, endRadius: 340))
            }
        }
        .onHover { hovered = $0 }
        .animation(reduceMotion ? nil : OrbitMotion.hover, value: hovered)
        .task(id: visible) {
            revealed = false
            guard visible else { return }
            await Task.yield()
            guard !Task.isCancelled else { return }
            withAnimation(reduceMotion ? nil : .spring(response: 0.62, dampingFraction: 0.80)) {
                revealed = true
            }
        }
    }

    private func artwork(scale: CGFloat) -> some View {
        SleekOpticalArtwork(theme: theme, magnification: scale, illuminated: hovered)
            .scaleEffect(reduceMotion ? 1 : (hovered ? 1.035 : (revealed ? 1 : 0.94)))
            .rotationEffect(.degrees(reduceMotion ? 0 : (hovered ? 1.5 : (revealed ? 0 : -4))))
            .offset(y: reduceMotion ? 0 : (hovered ? -5 : (revealed ? 0 : 10)))
            .opacity(reduceMotion || revealed ? 1 : 0.55)
            .animation(reduceMotion ? nil : .spring(response: 0.40, dampingFraction: 0.82), value: hovered)
    }

    private var copy: some View {
        VStack(alignment: .leading, spacing: 15) {
            OrbitModuleIcon(symbol: theme.orbitSymbol, size: 48)
            Text(title)
                .font(.system(size: wide ? 44 : 34, weight: .semibold))
                .fixedSize(horizontal: false, vertical: true)
            Text(subtitle)
                .font(.system(size: wide ? 17 : 15))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Button(action: action) {
                Label(actionTitle, systemImage: "magnifyingglass")
                    .padding(.horizontal, 8)
            }
            .buttonStyle(OrbitActionStyle(prominent: true))
            .padding(.top, 5)
        }
        .frame(minWidth: 215, maxWidth: .infinity, alignment: .leading)
    }
}
