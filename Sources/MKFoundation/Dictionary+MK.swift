import Foundation

public extension MKWrapper where Base == [String: Any] {
    /// 仅支持 JSON 兼容对象。不用于生成服务端签名。
    func sortedJSONString() throws -> String {
        let data = try JSONSerialization.data(withJSONObject: base, options: [.sortedKeys])
        return String(decoding: data, as: UTF8.self)
    }
}
