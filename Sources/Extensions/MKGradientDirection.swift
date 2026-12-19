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

    /// 渐变起点，使用 CAGradientLayer 的单位坐标。
    public var startPoint: CGPoint {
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

    /// 渐变终点，使用 CAGradientLayer 的单位坐标。
    public var endPoint: CGPoint {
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
