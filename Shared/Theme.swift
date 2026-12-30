import SwiftUI

/// The red circuit-board theme.
enum Theme {
    static let black = Color(red: 0.035, green: 0.004, blue: 0.008)
    static let blood = Color(red: 0.200, green: 0.012, blue: 0.030)
    static let neon = Color(red: 1.000, green: 0.180, blue: 0.220)
    static let ember = Color(red: 1.000, green: 0.480, blue: 0.480)
    static let white = Color(red: 1.000, green: 0.925, blue: 0.925)
    static let plate = Color(red: 0.230, green: 0.020, blue: 0.045)
    static let lit = Color(red: 0.720, green: 0.050, blue: 0.100)

    static let background = LinearGradient(colors: [blood, black],
                                           startPoint: .topLeading, endPoint: .bottomTrailing)

    static func mono(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
}

/// A rectangle with two corners cut off, like a chip.
struct Chamfer: InsettableShape {
    var cut: CGFloat = 8
    var inset: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        let r = rect.insetBy(dx: inset, dy: inset)
        var p = Path()
        p.move(to: CGPoint(x: r.minX + cut, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - cut))
        p.addLine(to: CGPoint(x: r.maxX - cut, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX, y: r.minY + cut))
        p.closeSubpath()
        return p
    }

    func inset(by amount: CGFloat) -> Chamfer {
        var copy = self
        copy.inset += amount
        return copy
    }
}

/// Faint traces running diagonally across the board, with a solder point at each end.
struct CircuitTraces: View {
    var body: some View {
        Canvas { context, size in
            // Each trace is a list of points, as fractions of the widget.
            let traces: [[(CGFloat, CGFloat)]] = [
                [(-0.02, 0.22), (0.10, 0.22), (0.22, 0.10), (0.46, 0.10)],
                [(-0.02, 0.27), (0.12, 0.27), (0.24, 0.15), (0.38, 0.15)],
                [(0.62, -0.02), (0.62, 0.05), (0.74, 0.17), (1.02, 0.17)],
                [(-0.02, 0.80), (0.08, 0.80), (0.20, 0.92), (0.44, 0.92)],
                [(0.56, 1.02), (0.56, 0.96), (0.70, 0.84), (0.90, 0.84)],
                [(1.02, 0.66), (0.95, 0.66), (0.86, 0.75), (0.86, 0.80)],
                [(0.00, 0.52), (0.04, 0.52), (0.09, 0.57), (0.09, 0.68)],
            ]
            for trace in traces {
                let points = trace.map { CGPoint(x: $0.0 * size.width, y: $0.1 * size.height) }
                var line = Path()
                line.addLines(points)
                context.stroke(line, with: .color(Theme.neon.opacity(0.30)), lineWidth: 1)
                if let end = points.last {
                    context.fill(Path(ellipseIn: CGRect(x: end.x - 2.5, y: end.y - 2.5, width: 5, height: 5)),
                                 with: .color(Theme.neon.opacity(0.75)))
                }
            }
        }
    }
}
