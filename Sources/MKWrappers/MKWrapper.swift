import Foundation
import UIKit

// MARK: - 前缀类型的声明及协议定义
// 前缀类型
public struct MKWrapper<Base> {
    public let base: Base
    public init(_ base: Base) {
        self.base = base
    }
}

// 兼容引用类型
public protocol MKCompatible: AnyObject { }

// 兼容值类型
public protocol MKCompatibleValue { }

// 获取兼容引用类型的命名空间持有者。
public extension MKCompatible {
    // 实例对象
    var mk: MKWrapper<Self> { MKWrapper(self) }
    // 类对象
    static var mk: MKWrapper<Self>.Type { MKWrapper<Self>.self }
}

// 获取兼容值类型的命名空间持有者。
public extension MKCompatibleValue {
    // 实例类型
    var mk: MKWrapper<Self> { MKWrapper(self) }
    // 静态类型
    static var mk: MKWrapper<Self>.Type { MKWrapper<Self>.self }
}

// MARK: - Foundation 类型
// 例如 String：extension String: MKCompatibleValue {}
extension CGFloat: MKCompatibleValue { }
extension Double: MKCompatibleValue { }
extension String: MKCompatibleValue { }
extension Date: MKCompatibleValue { }
extension Dictionary: MKCompatibleValue {}
extension URL: MKCompatibleValue { }
extension Bundle: MKCompatible { }
extension FileManager: MKCompatible { }
extension Int: MKCompatibleValue {}
extension Timer: MKCompatible {}
extension NSAttributedString: MKCompatible {}

// MARK: - UIKit 类型
extension UIFont: MKCompatible { }
extension UIImage: MKCompatible { }
extension UIColor: MKCompatible { }
extension UIView: MKCompatible { }
extension UIViewController: MKCompatible { }
extension CAGradientLayer: MKCompatible { }
