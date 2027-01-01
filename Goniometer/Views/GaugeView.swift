import SwiftUI

/// 270° dial, clockwise from bottom-left, with the reading centred.
struct GaugeView: View {
    let angle: Double

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let c = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            let r = side / 2 - 22
            let f = min(max(angle / 120, 0), 1)
            let end = (135 + 270 * f) * .pi / 180
            ZStack {
                Circle().stroke(Theme.card).frame(width: side - 2, height: side - 2).position(c)
                Circle().stroke(Theme.card).frame(width: side - 18, height: side - 18).position(c)
                arc(c, r, 1).stroke(Theme.card, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                arc(c, r, f).stroke(Theme.sand, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                Circle().fill(Theme.sand).frame(width: 18, height: 18)
                    .shadow(color: Theme.sand, radius: 8)
                    .position(x: c.x + r * cos(end), y: c.y + r * sin(end))
                VStack(spacing: 2) {
                    Text("\(Int(angle.rounded()))°")
                        .font(.system(size: side * 0.26, weight: .light)).monospacedDigit()
                    Text("Live Angle").foregroundStyle(.secondary)
                }.position(c)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: 280)
    }
    private func arc(_ c: CGPoint, _ r: CGFloat, _ f: Double) -> Path {
        Path { $0.addArc(center: c, radius: r, startAngle: .degrees(135),
                         endAngle: .degrees(135 + 270 * f), clockwise: false) }
    }
}
