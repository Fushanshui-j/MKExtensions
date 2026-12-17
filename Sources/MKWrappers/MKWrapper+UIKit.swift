import UIKit

extension UIFont: MKCompatible { }

extension UIImage: MKCompatible { }
extension UIColor: MKCompatible { }
extension UIView: MKCompatible { }
extension UIViewController: MKCompatible { }
extension CAGradientLayer: MKCompatible { }

public extension MKWrapper where Base == UIColor {
    static func hexString(_ value: String, _ alpha: Double = 1) -> UIColor {
        UIColor.hexString(value, alpha)
    }

    static func hex(_ value: Int, _ alpha: Double = 1) -> UIColor {
        UIColor.hex(value, alpha)
    }
}

@MainActor
public extension MKWrapper where Base: UIView {
    @discardableResult
    func setDashedBorder(color: UIColor, lineWidth: CGFloat = 1, cornerRadius: CGFloat? = nil,
                         style: MKDashedBorderStyle = .dashed(), dashPhase: CGFloat = 0,
                         insets: UIEdgeInsets = .zero) -> Base {
        base.setDashedBorder(color: color, lineWidth: lineWidth, cornerRadius: cornerRadius,
                             style: style, dashPhase: dashPhase, insets: insets)
    }

    @discardableResult
    func setLinearGradientBorder(colors: [UIColor], direction: MKGradientDirection,
                                 lineWidth: CGFloat = 1, cornerRadius: CGFloat? = nil,
                                 locations: [NSNumber]? = nil, insets: UIEdgeInsets = .zero) -> Base {
        base.setLinearGradientBorder(colors: colors, direction: direction, lineWidth: lineWidth,
                                     cornerRadius: cornerRadius, locations: locations, insets: insets)
    }

    func removeDashedBorder() { base.removeDashedBorder() }
    func removeLinearGradientBorder() { base.removeLinearGradientBorder() }
}
