import Foundation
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
