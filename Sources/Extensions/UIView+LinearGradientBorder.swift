/*
 MKLinearGradientBorderLayer 使用说明

 作用：
 - 为任意 UIView 及其子类添加线性渐变边框。
 - 仅通过独立 CAGradientLayer 和 CAShapeLayer 蒙版绘制边框，不修改 View 原有的
   backgroundColor、layer.borderColor、layer.borderWidth、子视图和事件响应。
 - 同一个 View 重复调用 setLinearGradientBorder 不会重复添加 Layer，而是更新已有边框。
 - Auto Layout 改变 View 的 bounds 后，边框尺寸和路径会自动更新。

 参数说明：
 - colors：渐变颜色，至少传入两个颜色。
 - direction：项目已有的 MKGradientDirection，用于设置常规渐变方向。
 - lineWidth：边框宽度，默认 1；负数会按 0 处理。
 - cornerRadius：边框圆角；传 nil 时自动跟随 view.layer.cornerRadius。
 - startPoint/endPoint：CAGradientLayer 单位坐标系中的自定义渐变起止点。
 - locations：每种颜色的位置；数量必须与 colors 相同，值必须位于 0...1 且按升序排列。
 - insets：边框相对于 View 边缘的内缩距离，默认 .zero。

 常规方向：
 view.setLinearGradientBorder(
     colors: [.systemOrange, .systemRed],
     direction: .leftToRight,
     lineWidth: 1,
     cornerRadius: 12,
     locations: [0, 1]
 )

 自定义方向及内边距：
 view.setLinearGradientBorder(
     colors: [.systemOrange, .systemRed],
     lineWidth: 1,
     cornerRadius: 12,
     startPoint: CGPoint(x: 0, y: 0),
     endPoint: CGPoint(x: 1, y: 1),
     locations: [0, 1],
     insets: UIEdgeInsets(top: 2, left: 2, bottom: 2, right: 2)
 )

 调用时机：
 - 在主线程创建或配置 View 时调用即可，不要求此时 View 已经得到最终尺寸。
 - 使用 UIColor.label、UIColor.systemBlue 等动态颜色时，在 traitCollection 变化后调用
   refreshLinearGradientBorder()，重新解析颜色并刷新尺寸和路径。
 - 手动修改 View 的 bounds、cornerRadius 或边框相关参数后，也可以调用
   refreshLinearGradientBorder() 主动刷新。

 移除边框：
 view.removeLinearGradientBorder()
 */

import UIKit

public extension UIView {

    /// 使用项目已有方向枚举设置线性渐变边框。
    /// - Parameters:
    ///   - colors: 按顺序参与渐变的颜色，至少需要两个。
    ///   - direction: 渐变的标准方向。
    ///   - lineWidth: 边框宽度，负数会按 0 处理。
    ///   - cornerRadius: 边框圆角；为 nil 时跟随 view.layer.cornerRadius。
    ///   - locations: 各颜色的位置，数量必须与 colors 相同且按 0...1 升序排列。
    ///   - insets: 边框相对于 View 边缘的内缩距离。
    /// - Returns: 当前 View，便于链式调用。
    @discardableResult
    func setLinearGradientBorder(
        colors: [UIColor],
        direction: MKGradientDirection,
        lineWidth: CGFloat = 1,
        cornerRadius: CGFloat? = nil,
        locations: [NSNumber]? = nil,
        insets: UIEdgeInsets = .zero
    ) -> Self {
        setLinearGradientBorder(
            colors: colors,
            lineWidth: lineWidth,
            cornerRadius: cornerRadius,
            startPoint: direction.startPoint,
            endPoint: direction.endPoint,
            locations: locations,
            insets: insets
        )
    }

    /// 使用自定义起止点设置线性渐变边框。
    /// - Parameters:
    ///   - colors: 按顺序参与渐变的颜色，至少需要两个。
    ///   - lineWidth: 边框宽度，负数会按 0 处理。
    ///   - cornerRadius: 边框圆角；为 nil 时跟随 view.layer.cornerRadius。
    ///   - startPoint: 渐变起点，使用 CAGradientLayer 的单位坐标系。
    ///   - endPoint: 渐变终点，使用 CAGradientLayer 的单位坐标系。
    ///   - locations: 各颜色的位置，数量必须与 colors 相同且按 0...1 升序排列。
    ///   - insets: 边框相对于 View 边缘的内缩距离。
    /// - Returns: 当前 View，便于链式调用。
    @discardableResult
    func setLinearGradientBorder(
        colors: [UIColor],
        lineWidth: CGFloat = 1,
        cornerRadius: CGFloat? = nil,
        startPoint: CGPoint = CGPoint(x: 0, y: 0.5),
        endPoint: CGPoint = CGPoint(x: 1, y: 0.5),
        locations: [NSNumber]? = nil,
        insets: UIEdgeInsets = .zero
    ) -> Self {
        guard colors.count >= 2 else {
            assertionFailure("线性渐变边框至少需要两个颜色")
            return self
        }

        let validatedLocations = validatedLinearGradientLocations(
            locations,
            colorCount: colors.count
        )
        let gradientLayer = reusableLinearGradientBorderLayer()

        CATransaction.begin()
        CATransaction.setDisableActions(true)

        gradientLayer.sourceColors = colors
        gradientLayer.colors = colors.map {
            $0.resolvedColor(with: traitCollection).cgColor
        }
        gradientLayer.gradientBorderWidth = max(0, lineWidth)
        gradientLayer.borderCornerRadius = cornerRadius
        gradientLayer.borderInsets = insets
        gradientLayer.startPoint = startPoint
        gradientLayer.endPoint = endPoint
        gradientLayer.locations = validatedLocations
        updateLinearGradientBorderGeometry(gradientLayer)

        CATransaction.commit()

        return self
    }

    /// 主动刷新边框尺寸、路径和动态颜色。
    func refreshLinearGradientBorder() {
        guard let gradientLayer = linearGradientBorderLayer else {
            return
        }

        CATransaction.begin()
        CATransaction.setDisableActions(true)

        gradientLayer.colors = gradientLayer.sourceColors.map {
            $0.resolvedColor(with: traitCollection).cgColor
        }
        updateLinearGradientBorderGeometry(gradientLayer)

        CATransaction.commit()
    }

    /// 移除当前 View 中所有由本扩展添加的线性渐变边框 Layer。
    func removeLinearGradientBorder() {
        matchingLinearGradientBorderLayers.forEach {
            $0.removeFromSuperlayer()
        }
    }

    /// 当前 View 中可复用的渐变边框 Layer。
    fileprivate var linearGradientBorderLayer: MKLinearGradientBorderLayer? {
        matchingLinearGradientBorderLayers
            .compactMap { $0 as? MKLinearGradientBorderLayer }
            .first
    }

    /// 当前 View 中名称与渐变边框标识一致的所有 Layer。
    private var matchingLinearGradientBorderLayers: [CALayer] {
        layer.sublayers?.filter {
            $0.name == mkLinearGradientBorderLayerName
        } ?? []
    }

    /// 复用已有渐变边框 Layer；不存在时创建，并清理异常重复 Layer。
    /// - Returns: 唯一且已绑定当前 View.layer 的渐变边框 Layer。
    private func reusableLinearGradientBorderLayer()
        -> MKLinearGradientBorderLayer {
        let matchingLayers = matchingLinearGradientBorderLayers

        if let existingLayer = matchingLayers
            .compactMap({ $0 as? MKLinearGradientBorderLayer })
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

        let gradientLayer = MKLinearGradientBorderLayer()
        gradientLayer.name = mkLinearGradientBorderLayerName

        // mask 只显示边框区域，不修改宿主 View 的背景和子视图结构。
        gradientLayer.zPosition = 1
        layer.addSublayer(gradientLayer)
        gradientLayer.attach(to: self)

        return gradientLayer
    }

    /// 使用当前 View.layer 的尺寸刷新指定渐变边框 Layer。
    /// - Parameter gradientLayer: 需要刷新的渐变边框 Layer。
    private func updateLinearGradientBorderGeometry(
        _ gradientLayer: MKLinearGradientBorderLayer
    ) {
        gradientLayer.refreshGeometry(for: layer)
    }

    /// 校验颜色位置数量、范围和排列顺序。
    /// - Parameters:
    ///   - locations: 待校验的颜色位置；为 nil 时使用系统默认分布。
    ///   - colorCount: 渐变颜色数量。
    /// - Returns: 校验通过的位置数组；未提供或校验失败时返回 nil。
    private func validatedLinearGradientLocations(
        _ locations: [NSNumber]?,
        colorCount: Int
    ) -> [NSNumber]? {
        guard let locations else {
            return nil
        }

        guard locations.count == colorCount else {
            assertionFailure("locations 数量必须与 colors 数量一致")
            return nil
        }

        let values = locations.map { CGFloat(truncating: $0) }
        guard values.allSatisfy({ $0.isFinite && (0...1).contains($0) }) else {
            assertionFailure("locations 必须位于 0...1 范围内")
            return nil
        }

        for index in values.indices.dropFirst()
        where values[index] < values[index - 1] {
            assertionFailure("locations 必须按升序排列")
            return nil
        }

        return locations
    }
}


/// 用于识别宿主 View 中渐变边框 Layer 的唯一名称。
private let mkLinearGradientBorderLayerName =
    "MKExtensions.linearGradientBorder"

/// 使用线性渐变和形状蒙版绘制圆角边框的 Layer。
private final class MKLinearGradientBorderLayer: CAGradientLayer {

    /// 使用独立名称，避免与 CALayer.borderWidth 冲突。
    var gradientBorderWidth: CGFloat = 1 {
        didSet {
            setNeedsLayout()
        }
    }

    /// 为 nil 时跟随宿主 UIView.layer.cornerRadius。
    var borderCornerRadius: CGFloat? {
        didSet {
            setNeedsLayout()
        }
    }

    /// 渐变边框相对于宿主 View 边缘的内缩距离。
    var borderInsets: UIEdgeInsets = .zero {
        didSet {
            setNeedsLayout()
        }
    }

    /// 保留 UIColor，以便在 traitCollection 变化后重新解析动态颜色。
    var sourceColors: [UIColor] = []

    /// 仅显示渐变 Layer 边框区域的形状蒙版。
    private let borderMaskLayer = CAShapeLayer()

    /// 当前被观察的宿主 Layer，使用弱引用避免延长其生命周期。
    private weak var observedHostLayer: CALayer?

    /// 监听宿主 Layer 尺寸变化的观察对象。
    private var boundsObservation: NSKeyValueObservation?

    /// 监听宿主 Layer 圆角变化的观察对象。
    private var cornerRadiusObservation: NSKeyValueObservation?

    /// 创建一个新的渐变边框 Layer，并完成基础配置。
    override init() {
        super.init()
        configure()
    }

    /// 创建 Core Animation 所需的 Layer 副本，并复制自定义边框配置。
    /// - Parameter layer: 被复制的源 Layer。
    override init(layer: Any) {
        super.init(layer: layer)

        if let sourceLayer = layer as? MKLinearGradientBorderLayer {
            gradientBorderWidth = sourceLayer.gradientBorderWidth
            borderCornerRadius = sourceLayer.borderCornerRadius
            borderInsets = sourceLayer.borderInsets
            sourceColors = sourceLayer.sourceColors
        }

        configure()
    }

    /// 从归档数据恢复 Layer，并完成基础配置。
    /// - Parameter coder: 用于解码 Layer 的归档对象。
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configure()
    }

    /// Layer 释放时取消所有宿主属性观察。
    deinit {
        detachFromHostLayer()
    }

    /// 从父 Layer 移除前取消观察，避免保留无效的回调关系。
    override func removeFromSuperlayer() {
        detachFromHostLayer()
        super.removeFromSuperlayer()
    }

    /// 绑定宿主 Layer，并监听尺寸和圆角变化以自动刷新边框。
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
            MainActor.assumeIsolated {
                guard let hostView,
                      let gradientLayer = hostView.linearGradientBorderLayer else {
                    return
                }

                gradientLayer.refreshGeometry(for: hostView.layer)
            }
        }

        cornerRadiusObservation = hostLayer.observe(
            \.cornerRadius,
             options: [.new]
        ) { [weak hostView] _, _ in
            MainActor.assumeIsolated {
                guard let hostView,
                      let gradientLayer = hostView.linearGradientBorderLayer,
                      gradientLayer.borderCornerRadius == nil else {
                    return
                }

                gradientLayer.refreshGeometry(for: hostView.layer)
            }
        }
    }

    /// 取消宿主 Layer 的尺寸和圆角观察。
    private func detachFromHostLayer() {
        boundsObservation?.invalidate()
        cornerRadiusObservation?.invalidate()
        boundsObservation = nil
        cornerRadiusObservation = nil
        observedHostLayer = nil
    }

    /// 根据宿主 Layer 的当前 bounds 刷新渐变 Layer 和蒙版路径。
    /// - Parameter hostLayer: 提供最新尺寸和圆角的宿主 Layer。
    func refreshGeometry(for hostLayer: CALayer) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)

        frame = hostLayer.bounds
        setNeedsLayout()

        CATransaction.commit()
    }

    /// 在 Layer 布局时重新计算边框矩形、线宽和圆角路径。
    override func layoutSublayers() {
        super.layoutSublayers()

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer {
            CATransaction.commit()
        }

        borderMaskLayer.frame = bounds

        let lineWidth = max(0, gradientBorderWidth)
        borderMaskLayer.lineWidth = lineWidth

        let insetBounds = bounds.inset(by: borderInsets)
        let borderRect = insetBounds.insetBy(
            dx: lineWidth / 2,
            dy: lineWidth / 2
        )

        guard lineWidth > 0,
              borderRect.width > 0,
              borderRect.height > 0 else {
            borderMaskLayer.path = nil
            return
        }

        let hostCornerRadius =
            borderCornerRadius ?? superlayer?.cornerRadius ?? 0
        let maximumRadius = min(borderRect.width, borderRect.height) / 2
        let pathCornerRadius = min(
            max(0, hostCornerRadius - lineWidth / 2),
            maximumRadius
        )

        borderMaskLayer.path = UIBezierPath(
            roundedRect: borderRect,
            cornerRadius: pathCornerRadius
        ).cgPath
    }

    /// 配置渐变类型、渲染比例和边框形状蒙版。
    private func configure() {
        type = .axial
        contentsScale = 1.0
        needsDisplayOnBoundsChange = true

        borderMaskLayer.fillColor = nil
        borderMaskLayer.strokeColor = UIColor.black.cgColor
        borderMaskLayer.lineCap = .round
        borderMaskLayer.lineJoin = .round
        borderMaskLayer.contentsScale = 1.0
        mask = borderMaskLayer
    }
}
