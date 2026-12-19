import UIKit

public extension UIColor {

    /// 当前颜色的反向颜色吗, 例如白色的反色是黑色
    var inverted: UIColor {
        var red: CGFloat = 0.0, green: CGFloat = 0.0, blue: CGFloat = 0.0, alpha: CGFloat = 0.0
        getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        let invertedColor = UIColor(red: 1.0 - red, green: 1.0 - green, blue: 1.0 - blue, alpha: alpha)
        return invertedColor
    }

    /// 根据 RGB 值获取 UIColor
    /// - Parameters:
    ///   - red: red
    ///   - green: green
    ///   - blue: blue
    ///   - alpha: 透明度，默认 1.0
    /// - Returns: UIColor
    static func color(_ red: Double, _ green: Double, _ blue: Double, _ alpha: Double = 1.0) -> UIColor {
        UIColor(red: red/255.0,
                green: green/255.0,
                blue: blue/255.0,
                alpha: alpha)
    }

    /// 十六进制数值转换为UIColor
    /// - Parameters:
    ///   - hex: 颜色16进制数值，例如：0x333333
    ///   - alpha: 透明度，默认 1.0
    /// - Returns: UIColor
    static func hex(_ hex: Int, _ alpha: Double = 1) -> UIColor {
        guard (0...0xFFFFFF).contains(hex) else { return .clear }
        return color(Double(hex >> 16), Double((hex >> 8) & 255), Double(hex & 255), alpha)
    }

    /// 接受三位或六位 RGB 字符串，可带 #、0x 或 0X 前缀。格式无效时返回透明色。
    static func hexString(_ value: String, _ alpha: Double = 1) -> UIColor {
        var digits = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if digits.hasPrefix("#") {
            digits.removeFirst()
        } else if digits.hasPrefix("0x") || digits.hasPrefix("0X") {
            digits.removeFirst(2)
        }
        if digits.count == 3 { digits = digits.map { "\($0)\($0)" }.joined() }
        guard digits.count == 6, digits.allSatisfy(\.isHexDigit), let rgb = Int(digits, radix: 16) else { return .clear }
        return hex(rgb, alpha)
    }

#if !os(watchOS)
    ///为浅色和深色模式创建不同颜色的UIColor。
    ///
    ///-Parameters：
    ///-light：在亮色/未指定模式下使用的颜色。
    ///-dark：在深色模式下使用的颜色。
    static func color(light: UIColor, dark: UIColor) -> UIColor {
        if #available(iOS 13.0, *) {
            return UIColor.init(dynamicProvider: { $0.userInterfaceStyle == .dark ? dark : light })
        } else {
            return light
        }
    }
#endif
}
