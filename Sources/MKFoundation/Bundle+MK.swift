import Foundation

public extension MKWrapper where Base == Bundle {

    /// 包名
    static var mainBundleName : String {
        return Base.main.infoDictionary?["CFBundleName"] as? String ?? ""
    }

    /// App显示名称
    static var appDisplayName : String {
        if let displayName = Base.main.infoDictionary?["CFBundleDisplayName"] as? String {
            return displayName
        }
        return ""
    }

    /// bundleIdentifier
    static var bundleIdentifier : String {
        return Base.main.infoDictionary?["CFBundleIdentifier"] as? String ?? ""
    }
}
