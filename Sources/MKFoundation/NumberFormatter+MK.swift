import Foundation

public extension NumberFormatter {
    /// 使用 NSNumberFormatter 的 NSNumberFormatterDecimalStyle 将 String 类型的数字转成 String 类型
    /// - Parameters:
    ///   - value: 数字字符串
    ///   - minimumFractionDigits: 最小小数位数
    ///   - maximumFractionDigits: 最大小数位数
    static func decimal(string: String, _ minimumFractionDigits: Int, _ maximumFractionDigits: Int) -> String {
        if let doubleValue = Double(string) {
            return decimal(double: doubleValue, minimumFractionDigits, maximumFractionDigits)
        }
        return string
    }

    /// 使用 NSNumberFormatter 的 NSNumberFormatterDecimalStyle 将 Double 类型的价格转成 String 类型
    /// - Parameters:
    ///   - value: 数字
    ///   - minimumFractionDigits: 最小小数位数
    ///   - maximumFractionDigits: 最大小数位数
    static func decimal(double: Double, _ minimumFractionDigits: Int, _ maximumFractionDigits: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = minimumFractionDigits
        formatter.maximumFractionDigits = maximumFractionDigits
        let number = NSNumber(value: double)
        let valueString = formatter.string(from: number) ?? String(double)
        return valueString
    }
}

public extension NumberFormatter {
    // MARK: - 配置枚举
    enum NumberUnit: Double {
        case hundred = 100             // 百
        case thousand = 1000           // 千
        case tenThousand = 10000       // 万
        case hundredThousand = 100000  // 十万
        case million = 1000000         // 百万
        case tenMillion = 10000000     // 千万
        case hundredMillion = 100000000 // 亿
        case billion = 1000000000      // 十亿
        case tenBillion = 10000000000  // 百亿
        case hundredBillion = 100000000000 // 千亿
        case trillion = 1000000000000  // 万亿
    }

    /// 将数字字符串转换为指定单位的带后缀字符串
    static func string(string: String, unit: NumberUnit, suffix: String) -> String {
        guard let double = Double(string) else {
            return "0"
        }

        return self.string(double: double, unit: unit, suffix: suffix)
    }
    /// 将数字转换为指定单位的带后缀字符串
    static func string(double: Double, unit: NumberUnit, suffix: String) -> String {
        let threshold = unit.rawValue

        // 如果数字小于阈值，直接返回原数字
        if double < threshold {
            return decimal(double: double, 0, 2)
        }

        // 计算单位值
        let unitValue = double / threshold

        // 使用 decimalFormatString 统一处理数字格式化
        let formattedString: String

        if unitValue.truncatingRemainder(dividingBy: 1) == 0 {
            // 整数情况：无小数位
            formattedString = decimal(double: unitValue, 0, 0)
        } else {
            // 小数情况：最多2位小数，自动去除末尾0
            formattedString = decimal(double: unitValue, 0, 2)
        }

        return "\(formattedString)\(suffix)"
    }
}
