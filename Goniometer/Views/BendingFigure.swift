import SwiftUI

/// Line figure on a 240×250 canvas that bends forward and back.
struct BendingFigure: View {
    @State private var bent = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let hip = UnitPoint(x: 87.0 / 240, y: 145.0 / 250)
    private let shoulder = UnitPoint(x: 156.0 / 240, y: 76.0 / 250)
    private let line = StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)

    var body: some View {
        ZStack {
            Path { p in // degree scale: 2 points per degree
                p.move(to: CGPoint(x: 45, y: 40))
                p.addLine(to: CGPoint(x: 45, y: 220))
                for i in 0...9 {
                    let y = 40 + CGFloat(i) * 20
                    let half: CGFloat = i % 3 == 0 ? 10 : 6
                    p.move(to: CGPoint(x: 45 - half, y: y))
                    p.addLine(to: CGPoint(x: i % 3 == 0 ? 55 : 45, y: y))
                }
            }.stroke(Theme.sand.opacity(0.5), lineWidth: 1.5)
            ForEach([0, 30, 60, 90], id: \.self) { d in
                Text("\(d)°").font(.system(size: 10)).foregroundStyle(Theme.sand)
                    .position(x: 20, y: 40 + CGFloat(d) * 2)
            }
            Circle().fill(Theme.sand).frame(width: 10, height: 10)
                .shadow(color: Theme.sand, radius: 6)
                .position(x: 45, y: bent ? 162 : 52)
            Path { p in
                p.addLines([CGPoint(x: 87, y: 145), CGPoint(x: 82, y: 192), CGPoint(x: 92, y: 240), CGPoint(x: 110, y: 240)])
                p.addLines([CGPoint(x: 106, y: 148), CGPoint(x: 104, y: 192), CGPoint(x: 110, y: 240)])
            }.stroke(Theme.sand, style: line)

            ZStack {
                Path { p in
                    p.addEllipse(in: CGRect(x: 158, y: 33, width: 44, height: 44))
                    p.move(to: CGPoint(x: 106, y: 148))
                    p.addQuadCurve(to: CGPoint(x: 168, y: 78), control: CGPoint(x: 135, y: 115))
                }.stroke(Theme.sand, style: line)
                Path { p in // glowing spine
                    p.move(to: CGPoint(x: 87, y: 145))
                    p.addCurve(to: CGPoint(x: 162, y: 67), control1: CGPoint(x: 90, y: 92), control2: CGPoint(x: 125, y: 60))
                }.stroke(Theme.sand, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .shadow(color: Theme.sand, radius: 8)
                RoundedRectangle(cornerRadius: 4).stroke(Theme.sand, lineWidth: 2)
                    .frame(width: 15, height: 30).rotationEffect(.degrees(20)).position(x: 85, y: 128)
                Path { p in
                    p.addLines([CGPoint(x: 156, y: 76), CGPoint(x: 160, y: 125), CGPoint(x: 166, y: 158)])
                }.stroke(Theme.sand, style: line)
                .rotationEffect(.degrees(bent ? -15 : 40), anchor: shoulder)
            }
            .rotationEffect(.degrees(bent ? 15 : -40), anchor: hip)
        }
        .frame(width: 240, height: 250)
        .onAppear {
            if !reduceMotion {
                withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) { bent = true }
            }
        }
        .accessibilityLabel("Person bending forward")
    }
}
