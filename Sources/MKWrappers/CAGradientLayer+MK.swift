
import UIKit

public enum MKGradientDirection {
    /// 从上到下
    case topToBottom
    /// 从左到右
    case leftToRight
    /// 从左上角到右下角
    case upleftToLowright
    /// 从右上角到左下角
    case uprightToLowleft

    var startPoint: CGPoint {
        switch self {
        case .topToBottom:
            return .zero
        case .leftToRight:
            return .zero
        case .upleftToLowright:
            return .zero
        case .uprightToLowleft:
            return CGPoint(x: 1.0, y: 0.0)
        }
    }

    var endPoint: CGPoint {
        switch self {
        case .topToBottom:
            return CGPoint(x: 0.0, y: 1.0)
        case .leftToRight:
            return CGPoint(x: 1.0, y: 0.0)
        case .upleftToLowright:
            return CGPoint(x: 1.0, y: 1.0)
        case .uprightToLowleft:
            return CGPoint(x: 0.0, y: 1.0)
        }
    }
}

public extension MKWrapper where Base: CAGradientLayer {
    /// 给定一组 UIColor ，生成渐变颜色的 CAGradientLayer
    /// - Parameters:
    ///   - colors: 颜色数组
    ///   - direction: 渐变方向
    ///   - size: CAGradientLayer 的大小
    /// - Returns: CAGradientLayer
    static func layer(linearGradient colors: [UIColor],
                      direction: MKGradientDirection,
                      size: CGSize = CGSize(width: 40, height: 20),
                      locations: [NSNumber]? = nil) -> CAGradientLayer {
        if size == .zero || colors.isEmpty {
            return CAGradientLayer()
        }

        let layer = CAGradientLayer()
        let cg_color = colors.map { $0.cgColor }
        layer.colors = cg_color
        layer.locations = locations

        layer.startPoint = direction.startPoint
        layer.endPoint = direction.endPoint

        layer.frame = CGRect(x: 0.0, y: 0.0, width: size.width, height: size.height)

        return layer
    }
}
