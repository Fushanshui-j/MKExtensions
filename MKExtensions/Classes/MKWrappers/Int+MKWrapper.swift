import Foundation

public extension MKWrapper where Base == Int {
    /// 获取可读的文件大小字符串（如 "5.2MB"）
    var fileSizeString: String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useMB, .useKB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: Int64(base))
    }
}
