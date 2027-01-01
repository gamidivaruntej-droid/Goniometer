import SwiftUI

enum Theme {
    private static func pick(_ light: UInt, _ dark: UInt) -> Color {
        Color(UIColor { t in
            let h = t.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat(h >> 16 & 255) / 255, green: CGFloat(h >> 8 & 255) / 255,
                           blue: CGFloat(h & 255) / 255, alpha: 1)
        })
    }
    static let sand = pick(0x80602F, 0xEFD6B8)        // champagne gold
    static let background = pick(0xF6ECDD, 0x090807)  // cream / black
    static let card = Color.gray.opacity(0.13)
}

extension View {
    func page() -> some View {
        scrollContentBackground(.hidden).background(Theme.background.ignoresSafeArea())
    }
}
