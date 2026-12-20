import UIKit

// MARK: - 计算富文本高度相关
public extension MKWrapper where Base: NSAttributedString {
    /// 返回一个根据矩形大小并拼接后缀的字符串
    /// - Parameters:
    ///   - suffix: 字符串后缀
    ///   - size: 矩形的大小
    /// - Returns: 拼接好的字符串
    func appending(suffix: NSAttributedString, size: CGSize) -> NSAttributedString {
        let text = NSMutableAttributedString(string: "")
        for character in base.string.indices {
            let end = base.string.index(after: character)
            let candidate = NSMutableAttributedString(attributedString: base.attributedSubstring(
                from: NSRange(base.string.startIndex..<end, in: base.string)))
            candidate.append(suffix)
            guard candidate.mk.height(thatFitsWidth: size.width) <= size.height else { break }
            text.setAttributedString(candidate)
        }
        return text.length == 0 ? suffix : text
    }

    /// 给定一个尺寸(最大宽度和最大高度)返回 CGRect
    /// - Parameter size: 尺寸(最大宽度和最大高度)
    func boundingRect(with size: CGSize) -> CGRect {
        let options: NSStringDrawingOptions = [.usesLineFragmentOrigin, .usesFontLeading]
        let rect = base.boundingRect(with: size, options: options, context: nil)
        return CGRect(x: ceil(rect.origin.x), y: ceil(rect.origin.y), width: ceil(rect.size.width), height: ceil(rect.size.height))
    }

    /// 给合适的尺寸、字体和最大行数，返回文本合适的尺寸
    /// - Parameters:
    ///   - size: 合适的尺寸
    ///   - maximumNumberOfLines: 最大行数
    /// - Returns: 文本合适的尺寸
    func size(thatFits size: CGSize, maximumNumberOfLines: Int = 0) -> CGSize {
        var size = self.boundingRect(with: size).size
        if maximumNumberOfLines > 0 {
            guard base.length > 0 else { return .zero }
            let attributes = base.attributes(at: 0, effectiveRange: nil)
            let font = attributes[.font] as? UIFont
            if let font = font {
                size.height = min(size.height, CGFloat(maximumNumberOfLines) * font.lineHeight)
            }
        }
        return size
    }

    /// 给定字体和最大行数，返回文本最大宽度
    /// - Parameters:
    ///   - maximumNumberOfLines: 最大行数
    /// - Returns: 文本最大宽度
    func width(with maximumNumberOfLines: Int = 0) -> CGFloat {
        let size = CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        return self.size(thatFits: size, maximumNumberOfLines: maximumNumberOfLines).width
    }

    /// 给定宽度、字体和最大行数，返回文本高度
    /// - Parameters:
    ///   - width: 宽度
    ///   - maximumNumberOfLines: 最大行数
    /// - Returns: 文本高度
    func height(thatFitsWidth width: CGFloat, maximumNumberOfLines: Int = 0) -> CGFloat {
        let size = CGSize(width: width, height: CGFloat.greatestFiniteMagnitude)
        return self.size(thatFits: size, maximumNumberOfLines: maximumNumberOfLines).height
    }
}
