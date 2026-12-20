import Foundation

/// 读取主程序版本，比较数字版本号，并记录上一次已处理的版本。
///
/// 在 App 中调用时，主程序是当前 App。在 App Extension 中调用时，主程序是扩展。
/// Swift Package 的版本标签和 CocoaPods 的版本号都不参与判断。
///
/// 先读取状态，完成引导后再保存版本。如果引导需要用户确认，请在确认回调中保存。
///
/// ```swift
/// let app = MKVersion()
/// if app.isFirstLaunch {
///     print("尚未记录版本")
/// } else if app.isUpdated {
///     print("从 " + app.previous + " 升级到 " + app.version)
/// }
/// app.markCurrentVersion()
/// ```
public struct MKVersion {

    /// 主程序的对外版本号，例如 `"1.2.0"`。通常对应 Xcode 的 Version。
    /// 从 `Bundle.main` 读取 `CFBundleShortVersionString`，读取失败时返回空字符串。
    public static var current: String { Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "" }

    /// 主程序的构建号，例如 `"42"`。通常对应 Xcode 的 Build。
    /// 从 `Bundle.main` 读取 `CFBundleVersion`，读取失败时返回空字符串。
    /// 仅改变构建号不会影响默认的升级、降级判断。
    public static var build: String { Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "" }

    /// 读写版本记录使用的偏好存储。测试时可以传入独立的存储空间。
    private let defaults: UserDefaults

    /// 保存版本记录的键。同一存储空间中使用相同键的实例会共享记录。
    private let key: String

    /// 本次用于比较和保存的版本号。默认取初始化时的 `current`，也可以手动传入以模拟升级。
    public let version: String

    /// 创建版本检查器。初始化只保存参数，不会写入版本记录。
    ///
    /// - Parameters:
    ///   - version: 本次要检查的版本。默认使用主程序版本号，例如 `"1.2.0"`。
    ///   - defaults: 存储版本记录的位置，默认使用 `UserDefaults.standard`。
    ///   - key: 版本记录的键，默认为 `"STORED_VERSION"`。不同功能需要独立记录时请使用不同的键。
    public init(version: String = MKVersion.current, defaults: UserDefaults = .standard, key: String = "STORED_VERSION") {
        self.version = version
        self.defaults = defaults
        self.key = key
    }

    /// 上一次调用 `markCurrentVersion()` 保存的版本号。没有记录时返回空字符串。
    /// 每次访问都会重新读取存储。如果要展示升级前的版本号，请在保存前先读取它。
    public var previous: String { defaults.string(forKey: key) ?? "" }

    /// 当前存储键下没有版本记录或记录为空时返回 `true`。
    /// 未调用过 `markCurrentVersion()`、清空记录或更换键后都可能为 `true`，无法据此确定首次安装时间。
    public var isFirstLaunch: Bool { previous.isEmpty }

    /// 本次版本高于已保存版本时返回 `true`，例如从 `1.2` 升级到 `1.10`。
    /// 任一版本为空时返回 `false`。应在调用 `markCurrentVersion()` 之前判断。
    public var isUpdated: Bool { !isFirstLaunch && !version.isEmpty && Self.compare(version, previous) == .orderedDescending }

    /// 本次版本低于已保存版本时返回 `true`，例如从 `2.0` 回退到 `1.9`。
    /// 任一版本为空时返回 `false`。可用于检测安装旧版测试包的情况。
    public var isDowngraded: Bool { !isFirstLaunch && !version.isEmpty && Self.compare(version, previous) == .orderedAscending }

    /// 将实例的 `version` 写入指定存储键，覆盖之前的记录。版本为空时跳过写入。
    /// 建议在首次引导或升级说明处理完成后调用。保存成功后，当前实例的 `previous` 等于 `version`，
    /// 此时 `isFirstLaunch`、`isUpdated` 和 `isDowngraded` 均为 `false`。
    public func markCurrentVersion() {
        if !version.isEmpty { defaults.set(version, forKey: key) }
    }

    /// 判断主程序版本号 `current` 是否达到指定版本。此方法不读取实例的 `version` 或历史记录。
    ///
    /// - Parameter minimum: 最低要求的数字版本号，例如 `"1.5"`。
    /// - Returns: 主程序版本不为空且大于或等于最低版本时返回 `true`。
    ///
    /// 例如主程序为 `1.5.0` 时，`MKVersion.isAtLeast("1.5")` 返回 `true`。
    public static func isAtLeast(_ minimum: String) -> Bool {
        !current.isEmpty && compare(current, minimum) != .orderedAscending
    }

    /// 从左到右按整数比较用点分隔的版本号。例如 `1.10 > 1.2`，`1.2 == 1.2.0`。
    ///
    /// - Parameters:
    ///   - lhs: 左侧版本号，例如本次版本。
    ///   - rhs: 右侧版本号，例如已保存的版本。
    /// - Returns: 左侧较小时为 `.orderedAscending`，相等时为 `.orderedSame`，左侧较大时为 `.orderedDescending`。
    /// - Important: 缺失、为空或无法转换为 `Int` 的段按 0 处理。仅适用于数字版本，不支持 `1.0.0-beta` 等预发布标识。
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
