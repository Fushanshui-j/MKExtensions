import UIKit

// MARK: - 截图
@MainActor public extension MKWrapper where Base: UIView {
    /// 返回一张视图截图
    func snapshotImage() -> UIImage? {
        // 1. 创建渲染器格式，设置不透明背景（与原 opaque = true 一致）
        let format = UIGraphicsImageRendererFormat.default()
        format.opaque = true          // 对应第二个参数 true
        format.scale = 0              // 0 表示自动使用设备主屏幕的 scale，与原第三个参数 0 一致

        // 2. 创建渲染器
        let renderer = UIGraphicsImageRenderer(bounds: base.bounds, format: format)

        // 3. 生成图片
        return renderer.image { ctx in
            base.drawHierarchy(in: base.bounds, afterScreenUpdates: true)
        }
    }
}

// MARK: - 动画相关
@MainActor private var makerWrapperViewRotatingKey: Void?
@MainActor public extension MKWrapper where Base: UIView {
    /// 开始进行心跳动画
    func startHeartbeat(fromValue: Double = 0.7, toValue: Double = 1.0 , duration: Double = 0.5) {
        let heartbeatAnimation = CABasicAnimation(keyPath: "transform.scale")
        heartbeatAnimation.fromValue = fromValue
        heartbeatAnimation.toValue = toValue
        heartbeatAnimation.duration = duration
        heartbeatAnimation.autoreverses = true
        heartbeatAnimation.repeatCount = .infinity
        heartbeatAnimation.isRemovedOnCompletion = false  // 保持动画状态
        base.layer.add(heartbeatAnimation, forKey: "heartbeat")
    }

    /// 停止心跳动画
    func stopHeartbeat() {
        base.layer.removeAnimation(forKey: "heartbeat")
    }

    /// 使视图抖动 0.05s
    func shake() {
        let animation = CABasicAnimation(keyPath: "position")
        animation.duration = 0.08
        animation.repeatCount = 2
        animation.autoreverses = true
        animation.fromValue = NSValue(cgPoint: CGPoint(x: base.center.x - 5, y: base.center.y))
        animation.toValue = NSValue(cgPoint: CGPoint(x: base.center.x + 5, y: base.center.y))
        base.layer.add(animation, forKey: "position")
    }

    ///  是否调用了 startRotating 旋转中
    var isRotating: Bool {
        get {
            if let value = objc_getAssociatedObject(base, &makerWrapperViewRotatingKey) as? Bool {
                return value
            }
            return false
        }
        nonmutating set { objc_setAssociatedObject(base, &makerWrapperViewRotatingKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }

    /// 开始旋转
    func startRotating(duration: CFTimeInterval = 0.5) {
        let rotation = CABasicAnimation(keyPath: "transform.rotation")
        rotation.fromValue = 0
        rotation.toValue = Double.pi * 2
        rotation.duration = duration
        rotation.repeatCount = Float.infinity
        rotation.isRemovedOnCompletion = false  // 保持动画状态
        base.layer.add(rotation, forKey: "wrapper.rotate")
        base.mk.isRotating = true
    }

    /// 停止旋转
    func stopRotating() {
        base.layer.removeAnimation(forKey: "wrapper.rotate")
        base.mk.isRotating = false
    }
}

// MARK: - 添加外阴影
@MainActor public extension MKWrapper where Base: UIView {
    /// 给视图设置外阴影
    /// - Parameters:
    ///   - color: 阴影颜色
    ///   - offset: 阴影的偏移量。四周阴影的偏移量为0
    ///   - radius: 模糊半径（blur）
    ///   - opacity: 阴影不透明度，它与 shadowColor 的 alpha 通道是相乘的关系。
    func addOuterShadow(color: UIColor, offset: CGSize = .zero, radius: CGFloat, opacity: CGFloat = 1.0) {
        base.layer.shadowColor = color.cgColor
        base.layer.shadowOffset = offset
        base.layer.shadowRadius = radius
        base.layer.shadowOpacity = Float(opacity)
        base.layer.shouldRasterize = true
        base.layer.rasterizationScale = base.traitCollection.displayScale
    }

    /// 给视图设置外阴影（性能优化版）
    /// - Parameters:
    ///   - color: 阴影颜色（不需要预先设置透明度）
    ///   - alpha: 阴影透明度 (0.0 - 1.0)
    ///   - offset: 阴影偏移量（正值表示右下方向，负值表示左上方向）
    ///   - radius: 阴影模糊半径
    ///   - corners: 阴影的圆角方向
    ///   - shadowCorners: 需要显示阴影的方向 [.top, .bottom, .left, .right]
    func addAdvancedOuterShadow(with color: UIColor,
                                       alpha: CGFloat,
                                       offset: CGSize = .zero,
                                       radius: CGFloat,
                                       corners: UIRectCorner = .allCorners,
                                       shadowCorners: [UIRectEdge] = [.top, .bottom, .left, .right]) {

        // 移除现有阴影
        base.layer.shadowPath = nil

        // 设置阴影属性
        base.layer.shadowColor = color.cgColor
        base.layer.shadowOpacity = Float(alpha)
        base.layer.shadowRadius = radius

        // 计算阴影偏移量（支持四周阴影和单边阴影）
        let shadowOffset = calculateOuterShadowOffset(for: shadowCorners, baseOffset: offset)
        base.layer.shadowOffset = shadowOffset

        // 创建阴影路径（性能关键）
        let shadowPath = createOuterShadowPath(for: shadowCorners,
                                               offset: offset,
                                               radius: radius,
                                               corners: corners)
        base.layer.shadowPath = shadowPath

        // 性能优化设置
        base.layer.shouldRasterize = true
        base.layer.rasterizationScale = base.traitCollection.displayScale
    }

    private func calculateOuterShadowOffset(for corners: [UIRectEdge], baseOffset: CGSize) -> CGSize {
        guard !corners.isEmpty else { return baseOffset }

        var offset = CGSize.zero
        for corner in corners {
            switch corner {
            case .top:
                offset.height -= abs(baseOffset.height)
            case .bottom:
                offset.height += abs(baseOffset.height)
            case .left:
                offset.width -= abs(baseOffset.width)
            case .right:
                offset.width += abs(baseOffset.width)
            default:
                break
            }
        }
        return offset
    }

    private func createOuterShadowPath(for shadowCorners: [UIRectEdge],
                                       offset: CGSize,
                                       radius: CGFloat,
                                       corners: UIRectCorner) -> CGPath? {

        let bounds = base.bounds
        guard !bounds.isEmpty else { return nil }

        // 计算阴影区域
        let shadowRect = calculateOuterShadowRect(for: shadowCorners,
                                                  bounds: bounds,
                                                  offset: offset)

        // 创建圆角路径
        let path: UIBezierPath

        if corners == .allCorners && radius > 0 {
            path = UIBezierPath(roundedRect: shadowRect, cornerRadius: radius)
        } else if corners != .allCorners && radius > 0 {
            path = UIBezierPath(roundedRect: shadowRect,
                                byRoundingCorners: corners,
                                cornerRadii: CGSize(width: radius, height: radius))
        } else {
            path = UIBezierPath(rect: shadowRect)
        }

        return path.cgPath
    }

    private func calculateOuterShadowRect(for corners: [UIRectEdge],
                                          bounds: CGRect,
                                          offset: CGSize) -> CGRect {

        let rect = bounds

        // 如果没有指定方向或指定了全部方向，返回四周阴影
        if corners.isEmpty || corners.contains([.top, .bottom, .left, .right]) {
            let expand = max(abs(offset.width), abs(offset.height))
            return rect.insetBy(dx: -expand, dy: -expand)
        }

        // 计算单边阴影的扩展区域
        var insets = UIEdgeInsets.zero

        for corner in corners {
            switch corner {
            case .top:
                insets.top = -abs(offset.height)
            case .bottom:
                insets.bottom = -abs(offset.height)
            case .left:
                insets.left = -abs(offset.width)
            case .right:
                insets.right = -abs(offset.width)
            default:
                break
            }
        }

        return rect.inset(by: insets)
    }
}

// MARK: - 设置圆角
@MainActor public extension MKWrapper where Base: UIView {
    /// 给视图切圆角
    /// - Parameters:
    ///   - corners: 圆角位置：【上，下，左，右】
    ///   - radius: 圆角弧度
    ///   - size: 视图的大小
    func roundedCorners(corners: UIRectCorner,
                               radius: CGFloat,
                               size: CGSize) {
        let rect = CGRect(origin: .zero, size: size)
        let path = UIBezierPath(roundedRect: rect,
                                byRoundingCorners: corners,
                                cornerRadii: CGSize(width: radius, height: radius))
        let layer = CAShapeLayer()
        layer.frame = rect
        layer.path = path.cgPath
        base.layer.mask = layer
        base.layer.masksToBounds = false
    }

    /// 给视图切圆角的同时设置阴影的方法
    /// - Parameters:
    ///   - corners: 圆角位置：【上，下，左，右】
    ///   - radius: 圆角弧度
    ///   - size: 视图的大小
    ///   - shadowLayer: 将需要添加阴影的 layer 回调，使用者可以在闭包中通过设置 layer 来设置阴影
    func roundedCorners(corners: UIRectCorner,
                               radius: CGFloat,
                               size: CGSize,
                               shadowLayer: ((_ layer: CALayer) -> Void)?) {
        // 1. 切圆角的视图
        let radianView = base
        let radianMask = CAShapeLayer()
        let roundedRect = CGRect(x: 0,
                                 y: 0,
                                 width: size.width,
                                 height: size.height)
        let cornerRadii = CGSize(width: radius, height: radius)
        radianMask.path = UIBezierPath(roundedRect: roundedRect,
                                       byRoundingCorners: corners,
                                       cornerRadii: cornerRadii).cgPath
        radianView.layer.mask = radianMask

        // 2. 是否添加阴影
        if radianView.superview == nil { return }
        if shadowLayer == nil { return }

        // 3. 加阴影的视图
        let shadowView = UIView(frame: radianView.frame)
        radianView.superview?.insertSubview(shadowView, belowSubview: radianView)
        shadowLayer?(shadowView.layer)
    }
}

// MARK: - Other
@MainActor public extension MKWrapper where Base: UIView {
    var viewController: UIViewController? {
        var view: UIView? = base
        while let currentView = view {
            if let nextResponder = currentView.next as? UIViewController {
                return nextResponder
            }
            view = currentView.superview
        }
        return nil

    }
}

// MARK: - 圆角与描边
//
// 这三个属性统一通过 `.mk` 命名空间访问：
// SwifterSwift 为 UIView 提供了同名的 `layerCornerRadius` 等属性（类扩展，只设置 layer），
// 放在 mk 下可以避免命名冲突；同时使用 UIButton.Configuration 的按钮需要把外观
// 同步到 configuration.background，只设置 layer 不生效，这里统一处理。
@MainActor public extension MKWrapper where Base: UIView {
    /// 圆角半径。
    var cornerRadius: CGFloat {
        get { base.layer.cornerRadius }
        nonmutating set {
            base.layer.cornerRadius = newValue
            base.layer.masksToBounds = newValue > 0
            (base as? UIButton)?.syncCornerStyleToConfigurationBackground()
        }
    }

    /// 描边颜色。
    var borderColor: UIColor? {
        get { base.layer.borderColor.map { UIColor(cgColor: $0) } }
        nonmutating set {
            base.layer.borderColor = newValue?.cgColor
            (base as? UIButton)?.syncCornerStyleToConfigurationBackground()
        }
    }

    /// 描边宽度。
    var borderWidth: CGFloat {
        get { base.layer.borderWidth }
        nonmutating set {
            base.layer.borderWidth = newValue
            (base as? UIButton)?.syncCornerStyleToConfigurationBackground()
        }
    }
}

// MARK: - 边框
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
