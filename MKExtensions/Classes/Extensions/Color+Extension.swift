import SwiftUI

public extension Color {
    /// 完全随机的 RGB 颜色
    static var random: Color {
        Color(
            red: .random(in: 0...1),
            green: .random(in: 0...1),
            blue: .random(in: 0...1)
        )
    }

    static func hexString(_ hexString: String, _ alpha: Double = 1.0) -> Color {
        Color(uiColor: .hexString(hexString, alpha))
    }

    static func hex(_ hex: Int, _ alpha: Double = 1.0) -> Color {
        Color(uiColor: .hex(hex, alpha))
    }
}

public extension ShapeStyle where Self == Color {
    /// 完全随机的 RGB 颜色
    static var random: Color {
        Color.random
    }

    static func hexString(_ hexString: String, _ alpha: Double = 1.0) -> Color {
        Color.hexString(hexString, alpha)
    }

    static func hex(_ hex: Int, _ alpha: Double = 1.0) -> Color {
        Color.hex(hex, alpha)
    }
}
