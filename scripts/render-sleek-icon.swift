import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

enum IconError: Error { case invalidSVG, invalidPath, invalidOutput }
func tokens(_ source: String, pattern: String) throws -> [String] {
    let regex = try NSRegularExpression(pattern: pattern)
    return regex.matches(in: source, range: NSRange(source.startIndex..., in: source)).compactMap {
        Range($0.range, in: source).map { String(source[$0]) }
    }
}
func attribute(_ node: XMLElement, _ name: String) -> String? {
    node.attribute(forName: name)?.stringValue
}
func geometry(_ source: String) throws -> CGPath {
    let values = try tokens(source, pattern: "[A-Za-z]|[-+]?(?:[0-9]*\\.[0-9]+|[0-9]+)")
    let path = CGMutablePath()
    var i = 0
    var point = CGPoint.zero
    func number() throws -> CGFloat {
        guard i < values.count, let value = Double(values[i]), value.isFinite else { throw IconError.invalidPath }
        i += 1
        return CGFloat(value)
    }
    func nextPoint() throws -> CGPoint {
        let x = try number()
        let y = try number()
        return CGPoint(x: x, y: y)
    }
    while i < values.count {
        let command = values[i]; i += 1
        switch command {
        case "M": point = try nextPoint(); path.move(to: point)
        case "L": point = try nextPoint(); path.addLine(to: point)
        case "H": point.x = try number(); path.addLine(to: point)
        case "V": point.y = try number(); path.addLine(to: point)
        case "Q": let control = try nextPoint(); point = try nextPoint(); path.addQuadCurve(to: point, control: control)
        case "C": let c1 = try nextPoint(); let c2 = try nextPoint(); point = try nextPoint(); path.addCurve(to: point, control1: c1, control2: c2)
        case "Z": path.closeSubpath()
        default: throw IconError.invalidPath
        }
    }
    return path
}
func color(_ hex: String) throws -> CGColor {
    guard hex.count == 7, hex.first == "#", let rgb = UInt32(hex.dropFirst(), radix: 16) else { throw IconError.invalidSVG }
    return CGColor(srgbRed: CGFloat((rgb >> 16) & 255) / 255,
                   green: CGFloat((rgb >> 8) & 255) / 255,
                   blue: CGFloat(rgb & 255) / 255, alpha: 1)
}
func draw(_ node: XMLElement, context: CGContext, inherited: [String: String] = [:]) throws {
    var style = inherited
    for key in ["fill", "stroke", "stroke-width", "stroke-linecap", "stroke-linejoin"] {
        if let value = attribute(node, key) { style[key] = value }
    }
    context.saveGState()
    defer { context.restoreGState() }
    if let transform = attribute(node, "transform") {
        guard transform.range(of: #"^translate\([0-9.]+ [0-9.]+\) scale\([0-9.]+\)$"#, options: .regularExpression) != nil else { throw IconError.invalidSVG }
        let values = try tokens(transform, pattern: "[0-9.]+").compactMap(Double.init)
        guard values.count == 3, values.allSatisfy({ $0.isFinite }), values[2] > 0 else { throw IconError.invalidSVG }
        context.translateBy(x: CGFloat(values[0]), y: CGFloat(values[1]))
        context.scaleBy(x: CGFloat(values[2]), y: CGFloat(values[2]))
    }
    switch node.localName ?? node.name ?? "" {
    case "svg", "g":
        for child in node.children ?? [] {
            if let element = child as? XMLElement { try draw(element, context: context, inherited: style) }
        }
    case "path":
        guard let d = attribute(node, "d") else { throw IconError.invalidSVG }
        let path = try geometry(d)
        if let fill = style["fill"], fill != "none" {
            context.setFillColor(try color(fill)); context.addPath(path); context.fillPath()
        }
        if let stroke = style["stroke"], stroke != "none" {
            guard let width = Double(style["stroke-width"] ?? ""), width > 0,
                  style["stroke-linecap"] == "round", style["stroke-linejoin"] == "round" else { throw IconError.invalidSVG }
            context.setStrokeColor(try color(stroke))
            context.setLineWidth(CGFloat(width)); context.setLineCap(.round); context.setLineJoin(.round)
            context.addPath(path); context.strokePath()
        }
    default: throw IconError.invalidSVG
    }
}
let args = CommandLine.arguments
guard args.count == 3 else { throw IconError.invalidOutput }
let document = try XMLDocument(contentsOf: URL(fileURLWithPath: args[1]), options: .nodeLoadExternalEntitiesNever)
guard let root = document.rootElement(), attribute(root, "viewBox") == "0 0 1024 1024",
      let space = CGColorSpace(name: CGColorSpace.sRGB),
      let context = CGContext(data: nil, width: 1024, height: 1024, bitsPerComponent: 8, bytesPerRow: 4096,
                              space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
else { throw IconError.invalidSVG }
context.clear(CGRect(x: 0, y: 0, width: 1024, height: 1024))
context.translateBy(x: 0, y: 1024)
context.scaleBy(x: 1, y: -1)
context.setAllowsAntialiasing(true)
context.setShouldAntialias(true)
try draw(root, context: context)
guard let image = context.makeImage(),
      let destination = CGImageDestinationCreateWithURL(URL(fileURLWithPath: args[2]) as CFURL, UTType.png.identifier as CFString, 1, nil)
else { throw IconError.invalidOutput }
CGImageDestinationAddImage(destination, image, nil)
guard CGImageDestinationFinalize(destination) else { throw IconError.invalidOutput }
