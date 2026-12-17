import UIKit

/// UIView 虚线边框的线段样式。
public enum MKDashedBorderStyle {
    /// 等长虚线。
    case dashed(length: CGFloat = 6, spacing: CGFloat = 4)
    /// 圆点线。
    case dotted(spacing: CGFloat = 4)
    /// 长划线与圆点交替的点划线。
    case dashDot(dashLength: CGFloat = 6, spacing: CGFloat = 4)
    /// 完全自定义的 CAShapeLayer 线段规则。
    case custom(pattern: [NSNumber], lineCap: CAShapeLayerLineCap = .butt)

    fileprivate func configuration(
        lineWidth: CGFloat
    ) -> (pattern: [NSNumber], lineCap: CAShapeLayerLineCap) {
        switch self {
        case .dashed(let length, let spacing):
            return (
                pattern: [
                    NSNumber(value: Double(max(0.01, length))),
                    NSNumber(value: Double(max(0.01, spacing)))
                ],
                lineCap: .round
            )
        case .dotted(let spacing):
            return (
                pattern: [
                    NSNumber(value: 0.01),
                    NSNumber(value: Double(max(lineWidth, spacing)))
                ],
                lineCap: .round
            )
        case .dashDot(let dashLength, let spacing):
            let validatedSpacing = max(0.01, spacing)
            return (
                pattern: [
                    NSNumber(value: Double(max(0.01, dashLength))),
                    NSNumber(value: Double(validatedSpacing)),
                    NSNumber(value: 0.01),
                    NSNumber(value: Double(validatedSpacing))
                ],
                lineCap: .round
            )
        case .custom(let pattern, let lineCap):
            let values = pattern.map { CGFloat(truncating: $0) }
            guard !values.isEmpty,
                  values.allSatisfy({ $0.isFinite && $0 >= 0 }),
                  values.contains(where: { $0 > 0 }) else {
                assertionFailure("自定义虚线 pattern 必须包含有效的非负数值")
                return MKDashedBorderStyle.dashed()
                    .configuration(lineWidth: lineWidth)
            }
            return (pattern: pattern, lineCap: lineCap)
        }
    }
}

public extension UIView {

    /// 为 View 添加可自动适配 bounds 变化的圆角虚线边框。
    /// - Parameters:
    ///   - color: 边框颜色。
    ///   - lineWidth: 边框宽度。
    ///   - cornerRadius: 边框圆角；为 nil 时跟随 view.layer.cornerRadius。
    ///   - style: 虚线、圆点线、点划线或自定义线段样式。
    ///   - dashPhase: 虚线起始位置的偏移量。
    ///   - insets: 边框相对于 View 边缘的内缩距离。
    /// - Returns: 当前 View，便于链式调用。
    @discardableResult
    func setDashedBorder(
        color: UIColor,
        lineWidth: CGFloat = 1,
        cornerRadius: CGFloat? = nil,
        style: MKDashedBorderStyle = .dashed(),
        dashPhase: CGFloat = 0,
        insets: UIEdgeInsets = .zero
    ) -> Self {
        let borderLayer = reusableDashedBorderLayer()

        CATransaction.begin()
        CATransaction.setDisableActions(true)

        borderLayer.sourceColor = color
        borderLayer.strokeColor = color
            .resolvedColor(with: traitCollection)
            .cgColor
        borderLayer.dashedBorderWidth = max(0, lineWidth)
        borderLayer.borderCornerRadius = cornerRadius
        borderLayer.borderStyle = style
        borderLayer.borderDashPhase = dashPhase
        borderLayer.borderInsets = insets
        borderLayer.refreshGeometry(for: layer)

        CATransaction.commit()

        return self
    }

    /// 主动刷新虚线边框的尺寸、路径和动态颜色。
    func refreshDashedBorder() {
        guard let borderLayer = dashedBorderLayer else {
            return
        }

        CATransaction.begin()
        CATransaction.setDisableActions(true)

        borderLayer.strokeColor = borderLayer.sourceColor
            .resolvedColor(with: traitCollection)
            .cgColor
        borderLayer.refreshGeometry(for: layer)

        CATransaction.commit()
    }

    /// 移除当前 View 中由本扩展添加的虚线边框。
    func removeDashedBorder() {
        matchingDashedBorderLayers.forEach {
            $0.removeFromSuperlayer()
        }
    }

    fileprivate var dashedBorderLayer: MKDashedBorderLayer? {
        matchingDashedBorderLayers
            .compactMap { $0 as? MKDashedBorderLayer }
            .first
    }

    private var matchingDashedBorderLayers: [CALayer] {
        layer.sublayers?.filter {
            $0.name == mkDashedBorderLayerName
        } ?? []
    }

    private func reusableDashedBorderLayer() -> MKDashedBorderLayer {
        let matchingLayers = matchingDashedBorderLayers

        if let existingLayer = matchingLayers
            .compactMap({ $0 as? MKDashedBorderLayer })
            .first {
            matchingLayers
                .filter { $0 !== existingLayer }
                .forEach { $0.removeFromSuperlayer() }
            existingLayer.attach(to: self)
            return existingLayer
        }

        matchingLayers.forEach {
            $0.removeFromSuperlayer()
        }

        let borderLayer = MKDashedBorderLayer()
        borderLayer.name = mkDashedBorderLayerName
        borderLayer.zPosition = 1
        layer.addSublayer(borderLayer)
        borderLayer.attach(to: self)

        return borderLayer
    }
}

private let mkDashedBorderLayerName = "MKExtensions.dashedBorder"

private final class MKDashedBorderLayer: CAShapeLayer {

    var sourceColor: UIColor = .clear

    var dashedBorderWidth: CGFloat = 1 {
        didSet {
            setNeedsLayout()
        }
    }

    var borderCornerRadius: CGFloat? {
        didSet {
            setNeedsLayout()
        }
    }

    var borderStyle: MKDashedBorderStyle = .dashed() {
        didSet {
            setNeedsLayout()
        }
    }

    var borderDashPhase: CGFloat = 0 {
        didSet {
            setNeedsLayout()
        }
    }

    var borderInsets: UIEdgeInsets = .zero {
        didSet {
            setNeedsLayout()
        }
    }

    private weak var observedHostLayer: CALayer?
    private var boundsObservation: NSKeyValueObservation?
    private var cornerRadiusObservation: NSKeyValueObservation?

    override init() {
        super.init()
        configure()
    }

    override init(layer: Any) {
        super.init(layer: layer)

        if let sourceLayer = layer as? MKDashedBorderLayer {
            sourceColor = sourceLayer.sourceColor
            dashedBorderWidth = sourceLayer.dashedBorderWidth
            borderCornerRadius = sourceLayer.borderCornerRadius
            borderStyle = sourceLayer.borderStyle
            borderDashPhase = sourceLayer.borderDashPhase
            borderInsets = sourceLayer.borderInsets
        }

        configure()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configure()
    }

    deinit {
        detachFromHostLayer()
    }

    override func removeFromSuperlayer() {
        detachFromHostLayer()
        super.removeFromSuperlayer()
    }

    @MainActor
    func attach(to hostView: UIView) {
        let hostLayer = hostView.layer
        guard observedHostLayer !== hostLayer else {
            return
        }

        detachFromHostLayer()
        observedHostLayer = hostLayer

        boundsObservation = hostLayer.observe(
            \.bounds,
            options: [.initial, .new]
        ) { [weak hostView] _, _ in
            // 观察的是 UIView 的根 Layer；UIKit 布局在主线程同步触发 KVO。
            // 保持同步刷新，避免把边框的尺寸更新延迟到下一个主队列任务。
            MainActor.assumeIsolated {
                guard let hostView,
                      let borderLayer = hostView.dashedBorderLayer else {
                    return
                }
                borderLayer.refreshGeometry(for: hostView.layer)
            }
        }

        cornerRadiusObservation = hostLayer.observe(
            \.cornerRadius,
            options: [.new]
        ) { [weak hostView] _, _ in
            // 与 bounds 的观察相同，宿主 UIView 的圆角也只在主线程修改。
            MainActor.assumeIsolated {
                guard let hostView,
                      let borderLayer = hostView.dashedBorderLayer,
                      borderLayer.borderCornerRadius == nil else {
                    return
                }
                borderLayer.refreshGeometry(for: hostView.layer)
            }
        }
    }

    func refreshGeometry(for hostLayer: CALayer) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)

        frame = hostLayer.bounds
        setNeedsLayout()
        layoutIfNeeded()

        CATransaction.commit()
    }

    override func layoutSublayers() {
        super.layoutSublayers()

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer {
            CATransaction.commit()
        }

        let validatedLineWidth = max(0, dashedBorderWidth)
        lineWidth = validatedLineWidth
        lineDashPhase = borderDashPhase

        let styleConfiguration = borderStyle.configuration(
            lineWidth: validatedLineWidth
        )
        lineDashPattern = styleConfiguration.pattern
        lineCap = styleConfiguration.lineCap

        let insetBounds = bounds.inset(by: borderInsets)
        let borderRect = insetBounds.insetBy(
            dx: validatedLineWidth / 2,
            dy: validatedLineWidth / 2
        )

        guard validatedLineWidth > 0,
              borderRect.width > 0,
              borderRect.height > 0 else {
            path = nil
            return
        }

        let hostCornerRadius =
            borderCornerRadius ?? superlayer?.cornerRadius ?? 0
        let maximumRadius = min(borderRect.width, borderRect.height) / 2
        let pathCornerRadius = min(
            max(0, hostCornerRadius - validatedLineWidth / 2),
            maximumRadius
        )

        path = UIBezierPath(
            roundedRect: borderRect,
            cornerRadius: pathCornerRadius
        ).cgPath
    }

    private func configure() {
        fillColor = UIColor.clear.cgColor
        lineJoin = .round
        contentsScale = 1.0
        needsDisplayOnBoundsChange = true
    }

    private func detachFromHostLayer() {
        boundsObservation?.invalidate()
        cornerRadiusObservation?.invalidate()
        boundsObservation = nil
        cornerRadiusObservation = nil
        observedHostLayer = nil
    }
}
