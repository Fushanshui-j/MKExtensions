import Foundation

/// 数字段版本号。标记时机由应用决定，默认保留原有版本存储键。
public struct MKVersion {
    public static var current: String { Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "" }
    public static var build: String { Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "" }

    private let defaults: UserDefaults
    private let key: String
    public let version: String

    public init(version: String = MKVersion.current, defaults: UserDefaults = .standard, key: String = "STORED_VERSION") {
        self.version = version
        self.defaults = defaults
        self.key = key
    }

    public var previous: String { defaults.string(forKey: key) ?? "" }
    public var isFirstLaunch: Bool { previous.isEmpty }
    public var isUpdated: Bool { !isFirstLaunch && !version.isEmpty && Self.compare(version, previous) == .orderedDescending }
    public var isDowngraded: Bool { !isFirstLaunch && !version.isEmpty && Self.compare(version, previous) == .orderedAscending }

    public func markCurrentVersion() {
        if !version.isEmpty { defaults.set(version, forKey: key) }
    }

    public static func isAtLeast(_ minimum: String) -> Bool {
        !current.isEmpty && compare(current, minimum) != .orderedAscending
    }

    /// 按点分段比较，缺失段按 0 处理。只用于纯数字版本，不解析 SemVer 预发布标识。
    public static func compare(_ lhs: String, _ rhs: String) -> ComparisonResult {
        let a = lhs.split(separator: ".", omittingEmptySubsequences: false)
        let b = rhs.split(separator: ".", omittingEmptySubsequences: false)
        for i in 0..<max(a.count, b.count) {
            let x = i < a.count ? Int(a[i]) ?? 0 : 0
            let y = i < b.count ? Int(b[i]) ?? 0 : 0
            if x != y { return x < y ? .orderedAscending : .orderedDescending }
        }
        return .orderedSame
    }
}
