import Foundation

public extension MKWrapper where Base == URL {
    /// 获取可读的文件大小字符串（如 "5.2MB"）
    var fileSizeString: String? {
        guard let bytes = fileSizeInBytes else { return nil }

        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useMB, .useKB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: Int64(bytes))
    }

    /// 获取文件大小（字节）
    var fileSizeInBytes: Int? {
        do {
            let values = try base.resourceValues(forKeys: [.fileSizeKey])
            return values.fileSize
        } catch {
            return nil
        }
    }

    /// 检查是否超过指定大小（MB）
    func isLargerThan(megabytes: Int) -> Bool {
        guard let bytes = fileSizeInBytes else { return false }
        guard megabytes >= 0, megabytes <= Int.max / 1_048_576 else { return false }
        return bytes > megabytes * 1_048_576
    }
}

public extension MKWrapper where Base == URL {
    /// 判断给定的 URL 是否是本地文件 URL（`file://` 协议）
    /// - Returns: `true` 如果是本地文件 URL，否则 `false`
    var isLocalURL: Bool {
        // 检查 URL 的 scheme 是否是 "file"（不区分大小写）
        return base.scheme?.lowercased() == "file"
    }

    /// 判断给定的 URL 是否是网络 URL（`http://` 或 `https://` 协议）
    /// - Returns: `true` 如果是网络 URL，否则 `false`
    var isNetworkURL: Bool {
        // 获取 URL 的 scheme 并转为小写（兼容大小写不一致的情况）
            guard let scheme = base.scheme?.lowercased() else {
                // 如果 scheme 不存在，则不是合法的网络 URL
                return false
            }
            // 检查是否是 http 或 https 协议
            return scheme == "http" || scheme == "https"
    }

    /// 判断给定的 URL 是否指向本地文件（包括 Bundle、沙盒目录等）
    /// - Returns: `true` 如果是本地文件路径，否则 `false`
    var isLocalFileURL: Bool {
        guard base.isFileURL else { return false }
        let fm = FileManager.default
        let roots = [Bundle.main.bundleURL, fm.temporaryDirectory]
            + fm.urls(for: .documentDirectory, in: .userDomainMask)
            + fm.urls(for: .libraryDirectory, in: .userDomainMask)
        let path = base.standardizedFileURL.resolvingSymlinksInPath().pathComponents
        return roots.contains { path.starts(with: $0.standardizedFileURL.resolvingSymlinksInPath().pathComponents) }
    }
}
