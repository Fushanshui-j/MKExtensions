import UIKit
// MARK: - BASE 64 编码&解码
public extension MKWrapper where Base == String {
    /// 对当前字符串进行 BASE 64 编码，并且返回结果
    var base64Encode: String {
        let data = base.data(using: .utf8)
        if let result = data?.base64EncodedString(options: []) {
            return result
        }
        return ""
    }

    /// 对当前字符串进行 BASE 64 解码，并且返回结果
    var base64Decode: String {
        if let data = Data(base64Encoded: base),
           let result = String(data: data, encoding: .utf8) {
            return result
        }
        return ""
    }

    /// URLEncoded编码
    var urlEncoded: String {
        // does not include "?" or "/" due to RFC 3986 - Section 3.4
        let generalDelimitersToEncode = ":#[]@"
        let subDelimitersToEncode = "!$&'()*+,;="

        var allowedCharacterSet = CharacterSet.urlQueryAllowed
        allowedCharacterSet.remove(charactersIn: "\(generalDelimitersToEncode)\(subDelimitersToEncode)")
        let encodeUrlString = base.addingPercentEncoding(withAllowedCharacters:
                                                            allowedCharacterSet)
        return encodeUrlString ?? ""
    }

    /// URLDecode解码
    var urlDecoded: String {
        return base.replacingOccurrences(of: "+", with: " ").removingPercentEncoding ?? ""
    }
}

// MARK: - 给当前文件追加路径
public extension MKWrapper where Base == String {
    /// 给当前文件路径追加文档目录（保留子路径结构）
    var appendDocumentDir: String {
        guard let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return ""
        }
        let subpath = base.replacingOccurrences(of: "^/", with: "", options: .regularExpression)
        return documentsURL.appendingPathComponent(subpath).path
    }

    /// 给当前文件路径追加缓存目录（保留子路径结构）
    var appendCacheDir: String {
        guard let cachesURL = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first else {
            return ""
        }
        let subpath = base.replacingOccurrences(of: "^/", with: "", options: .regularExpression)
        return cachesURL.appendingPathComponent(subpath).path
    }

    /// 给当前文件路径追加临时目录（保留子路径结构）
    var appendTempDir: String {
        let tempURL = FileManager.default.temporaryDirectory
        let subpath = base.replacingOccurrences(of: "^/", with: "", options: .regularExpression)
        return tempURL.appendingPathComponent(subpath).path
    }
}

public extension MKWrapper where Base == String {
    /// 当前字符串是否是 GIF 文件地址
    var isGIF: Bool {
        let lowercase = base.lowercased()
        return lowercase.hasSuffix(".gif")
    }


    var isJSONString: Bool {
        (try? JSONSerialization.jsonObject(with: Data(base.utf8))) != nil
    }
}

public extension MKWrapper where Base == String {
    /// 提取字符串中第一个匹配的数字并返回
    var extractFirstNumber: Double? {
        // 正则表达式匹配字符串中的数字（整数或小数）
        let pattern = "\\d+(\\.\\d+)?"
        if let range = base.range(of: pattern, options: .regularExpression) {
            let numberString = base[range]
            return Double(numberString)
        }
        return nil
    }

    func truncate(maxBytes: Int) -> String {
        guard maxBytes > 0 else { return "" }
        var remaining = maxBytes
        return String(base.prefix { character in
            remaining -= character.utf8.count
            return remaining >= 0
        })
    }
}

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
