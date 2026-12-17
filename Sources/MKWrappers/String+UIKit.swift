import UIKit
// MARK: - 计算字符串高度相关
public extension MKWrapper where Base == String {
    /// 返回一个根据矩形大小并拼接后缀的字符串
    /// - Parameters:
    ///   - suffix: 字符串后缀
    ///   - font: 字体
    ///   - size: 矩形的大小
    /// - Returns: 拼接好的字符串
    func appending(suffix: String, font: UIFont, size: CGSize) -> String {
        var prefix = ""
        for character in base {
            let candidate = prefix + String(character) + suffix
            guard candidate.mk.height(thatFitsWidth: size.width, font: font) <= size.height else { break }
            prefix.append(character)
        }
        return prefix + suffix
    }

    /// 给定一个尺寸和 [NSAttributedString.Key: Any] 返回 CGRect
    /// - Parameters:
    ///   - size: 尺寸
    ///   - attributes: [NSAttributedString.Key: Any]
    /// - Returns: 文本的 CGRect
    func boundingRect(with size: CGSize, attributes: [NSAttributedString.Key: Any]) -> CGRect {
        let options: NSStringDrawingOptions = [.usesLineFragmentOrigin, .usesFontLeading]
        let rect = base.boundingRect(with: size, options: options, attributes: attributes, context: nil)
        return CGRect(x: ceil(rect.origin.x), y: ceil(rect.origin.y), width: ceil(rect.size.width), height: ceil(rect.size.height))
    }

    /// 给合适的尺寸、字体和最大行数，返回文本合适的尺寸
    /// - Parameters:
    ///   - size: 合适的尺寸
    ///   - font: 字体
    ///   - maximumNumberOfLines: 最大行数
    /// - Returns: 文本合适的尺寸
    func size(thatFits size: CGSize, font: UIFont, maximumNumberOfLines: Int = 0) -> CGSize {
        let attributes: [NSAttributedString.Key: Any] = [.font: font]
        var size = self.boundingRect(with: size, attributes: attributes).size
        if maximumNumberOfLines > 0 {
            size.height = min(size.height, CGFloat(maximumNumberOfLines) * font.lineHeight)
        }
        return size
    }

    /// 给定字体和最大行数，返回文本最大宽度
    /// - Parameters:
    ///   - font: 字体
    ///   - maximumNumberOfLines: 最大行数
    /// - Returns: 文本最大宽度
    func width(with font: UIFont, maximumNumberOfLines: Int = 0) -> CGFloat {
        let size = CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        return self.size(thatFits: size, font: font, maximumNumberOfLines: maximumNumberOfLines).width
    }

    /// 给定宽度、字体和最大行数，返回文本高度
    /// - Parameters:
    ///   - width: 宽度
    ///   - font: 字体
    ///   - maximumNumberOfLines: 最大行数
    /// - Returns: 文本高度
    func height(thatFitsWidth width: CGFloat, font: UIFont, maximumNumberOfLines: Int = 0) -> CGFloat {
        let size = CGSize(width: width, height: CGFloat.greatestFiniteMagnitude)
        return self.size(thatFits: size, font: font, maximumNumberOfLines: maximumNumberOfLines).height
    }
}
