import UIKit

// MARK: - 将 UIColor、UILayer 和 UIView 转化成 UIImage 的方法
@MainActor public extension MKWrapper where Base == UIImage {
    /// 获取图片所有像素的平均颜色。
    /// - Returns: 图片无法转换为 CIImage 时返回 nil。
    func averageColor() -> UIColor? {
        MKImageColorAnalyzer.averageColor(of: base)
    }

    /// 获取图片中最具代表性的主色。
    /// - Parameter sampleDimension: 取色采样图的最长边，默认 40pt。
    /// - Returns: 未找到有效像素时返回 nil。
    func dominantColor(sampleDimension: CGFloat = 40.0) -> UIColor? {
        dominantColors(maxCount: 1, sampleDimension: sampleDimension).first
    }

    /// 获取图片中多个按代表性排序的候选主色。
    /// - Parameters:
    ///   - maxCount: 最多返回的候选色数量。
    ///   - sampleDimension: 取色采样图的最长边，默认 40pt。
    /// - Returns: 按颜色代表性从高到低排序的候选色。
    func dominantColors(maxCount: Int = 5,
                               sampleDimension: CGFloat = 40.0) -> [UIColor] {
        MKImageColorAnalyzer.dominantColors(of: base,
                                            maxCount: maxCount,
                                            sampleDimension: sampleDimension)
    }

    /// 将 UIColor 转换成 UIImage 的方法
    /// - Parameter color: UIColor
    /// - Parameter size: UIImage 大小，默认 CGSize(width: 1.0, height: 1.0)
    /// - Returns: UIImage
    static func image(with color: UIColor,
                             size: CGSize = CGSize(width: 1.0, height: 1.0)) -> UIImage {
        let rect = CGRect(x: 0.0, y: 0.0, width: size.width, height: size.height)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        format.preferredRange = .standard
        return UIGraphicsImageRenderer(size: rect.size, format: format).image { context in
            context.cgContext.setFillColor(color.cgColor)
            context.cgContext.fill(rect)
        }
    }

    /// 给定一组 UIColor ，生成线性渐变颜色的 UIImage
    /// - Parameters:
    ///   - colors: 颜色数组
    ///   - direction: 渐变方向
    ///   - size: UIImage 大小
    /// - Returns: UIImage
    static func image(linearGradient colors: [UIColor],
                             direction: MKGradientDirection,
                             size: CGSize = CGSize(width: 40, height: 20),
                             locations: [NSNumber]? = nil) -> UIImage {
        if size == .zero || colors.isEmpty {
            return UIImage()
        }

        let layer = CAGradientLayer.mk.layer(linearGradient: colors, direction: direction, size: size, locations: locations)
        return image(with: layer)
    }

    /// 将 CAGradientLayer 的 colors 转成 UIImage
    /// - Parameter layer: CAGradientLayer
    /// - Returns: UIImage
    static func image(with layer: CAGradientLayer) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = layer.contentsScale
        format.opaque = false
        format.preferredRange = .standard
        return UIGraphicsImageRenderer(size: layer.frame.size, format: format).image { context in
            layer.render(in: context.cgContext)
        }
    }

    /// 将 UIView 转换成 UIImage 的方法
    /// - Parameter view: 要转换成 UIImage 的视图
    /// - Parameter size: UIImage 大小，默认为 view 的大小; 当为 zero 的时候也是 view 的大小
    /// - Returns: UIImage
    static func image(convert view: UIView,
                             size: CGSize = .zero) -> UIImage {
        var size = size
        if size == .zero {
            size = view.frame.size
        }

        let format = UIGraphicsImageRendererFormat()
        format.scale = view.traitCollection.displayScale
        format.opaque = false
        format.preferredRange = .standard
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            view.layer.render(in: context.cgContext)
        }
    }

    /// 给图片添加圆角
    func withRoundedCorners(radius: CGFloat) -> UIImage? {
        let format = UIGraphicsImageRendererFormat()
        format.scale = base.scale
        format.opaque = false
        format.preferredRange = .standard
        return UIGraphicsImageRenderer(size: base.size, format: format).image { _ in
            let rect = CGRect(origin: .zero, size: base.size)
            let path = UIBezierPath(roundedRect: rect, cornerRadius: radius)
            path.addClip()
            base.draw(in: rect)
        }
    }

    /// 给图片添加圆角（支持指定角）
    func withRoundedCorners(radius: CGFloat, corners: UIRectCorner) -> UIImage? {
        let format = UIGraphicsImageRendererFormat()
        format.scale = base.scale
        format.opaque = false
        format.preferredRange = .standard
        return UIGraphicsImageRenderer(size: base.size, format: format).image { _ in
            let rect = CGRect(origin: .zero, size: base.size)
            let path = UIBezierPath(roundedRect: rect,
                                    byRoundingCorners: corners,
                                    cornerRadii: CGSize(width: radius, height: radius))
            path.addClip()
            base.draw(in: rect)
        }
    }
}

public extension MKWrapper where Base == UIImage {
    /// 压缩图像
    func compressImage(maxSizeKB: Int) -> Data? {

        let image = base

        guard maxSizeKB > 0, maxSizeKB <= Int.max / 1024, image.size.width > 0, image.size.height > 0 else { return nil }
        let maxFileSize = maxSizeKB * 1024
        var currentImage = image
        var compression: CGFloat = 1.0
        var imageData: Data?

        // 先尝试调整质量
        for _ in 0..<5 {
            imageData = currentImage.jpegData(compressionQuality: compression)
            if let data = imageData, data.count <= maxFileSize {
                return data
            }
            compression -= 0.1
        }

        // 如果仍不满足，缩小尺寸
        var scaleFactor: CGFloat = 0.9
        while scaleFactor > 0.1 {
            let newSize = CGSize(
                width: currentImage.size.width * scaleFactor,
                height: currentImage.size.height * scaleFactor
            )
            let renderer = UIGraphicsImageRenderer(size: newSize)
            currentImage = renderer.image { _ in
                currentImage.draw(in: CGRect(origin: .zero, size: newSize))
            }

            if let data = currentImage.jpegData(compressionQuality: 0.5),
               data.count <= maxFileSize {
                return data
            }
            scaleFactor -= 0.1
        }

        return nil
    }

}
