
import UIKit
import CoreImage

private enum MKImageColorAnalyzer {
    private struct ColorBucket {
        var count = 0
        var redTotal = 0
        var greenTotal = 0
        var blueTotal = 0
    }

    private struct ColorCandidate {
        let color: UIColor
        let red: CGFloat
        let green: CGFloat
        let blue: CGFloat
    }

    private static let context = CIContext()
    private static let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()

    /// 使用 CIAreaAverage 将整张图片收敛为一个像素，得到平均色。
    static func averageColor(of image: UIImage) -> UIColor? {
        guard let inputImage = image.ciImage ?? CIImage(image: image) else {
            return nil
        }

        let parameters: [String: Any] = [
            kCIInputImageKey: inputImage,
            kCIInputExtentKey: CIVector(cgRect: inputImage.extent)
        ]
        guard let outputImage = CIFilter(name: "CIAreaAverage", parameters: parameters)?.outputImage else {
            return nil
        }

        var rgba = [UInt8](repeating: 0, count: 4)
        context.render(outputImage,
                       toBitmap: &rgba,
                       rowBytes: 4,
                       bounds: CGRect(x: 0, y: 0, width: 1, height: 1),
                       format: .RGBA8,
                       colorSpace: colorSpace)

        return UIColor(red: CGFloat(rgba[0]) / 255.0,
                       green: CGFloat(rgba[1]) / 255.0,
                       blue: CGFloat(rgba[2]) / 255.0,
                       alpha: CGFloat(rgba[3]) / 255.0)
    }

    /// 缩小图片并统计颜色分桶，避免遍历原始大图造成不必要的性能开销。
    static func dominantColors(of image: UIImage,
                               maxCount: Int,
                               sampleDimension: CGFloat) -> [UIColor] {
        guard maxCount > 0,
              sampleDimension > 0,
              image.size.width > 0,
              image.size.height > 0 else {
            return []
        }

        guard let pixelData = pixelData(of: image, sampleDimension: sampleDimension) else {
            return []
        }

        let filteredBuckets = makeBuckets(from: pixelData.bytes, ignoresNearWhite: true)
        let buckets = filteredBuckets.isEmpty
            ? makeBuckets(from: pixelData.bytes, ignoresNearWhite: false)
            : filteredBuckets

        return candidates(from: buckets, maxCount: maxCount).map(\.color)
    }

    private static func pixelData(of image: UIImage,
                                  sampleDimension: CGFloat) -> (bytes: [UInt8], width: Int, height: Int)? {
        let scale = min(sampleDimension / max(image.size.width, image.size.height), 1.0)
        let targetSize = CGSize(width: max(1.0, round(image.size.width * scale)),
                                height: max(1.0, round(image.size.height * scale)))

        // UIImage.draw(in:) 会处理图片方向，确保横竖图使用相同的取色流程。
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0
        format.opaque = false
        let sampledImage = UIGraphicsImageRenderer(size: targetSize, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }

        guard let cgImage = sampledImage.cgImage else {
            return nil
        }

        let width = cgImage.width
        let height = cgImage.height
        let bytesPerPixel = 4
        let bytesPerRow = width * bytesPerPixel
        var bytes = [UInt8](repeating: 0, count: height * bytesPerRow)

        guard let bitmapContext = CGContext(data: &bytes,
                                            width: width,
                                            height: height,
                                            bitsPerComponent: 8,
                                            bytesPerRow: bytesPerRow,
                                            space: colorSpace,
                                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
                                                | CGBitmapInfo.byteOrder32Big.rawValue) else {
            return nil
        }

        bitmapContext.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        return (bytes, width, height)
    }

    private static func makeBuckets(from bytes: [UInt8],
                                    ignoresNearWhite: Bool) -> [Int: ColorBucket] {
        let bytesPerPixel = 4
        var buckets: [Int: ColorBucket] = [:]

        for offset in stride(from: 0, to: bytes.count, by: bytesPerPixel) {
            let alpha = Int(bytes[offset + 3])

            // 透明像素和抗锯齿边缘不参与主色统计。
            guard alpha >= 64 else {
                continue
            }

            // CGContext 使用预乘 Alpha，这里还原像素原本的 RGB。
            let red = min(255, Int(bytes[offset]) * 255 / alpha)
            let green = min(255, Int(bytes[offset + 1]) * 255 / alpha)
            let blue = min(255, Int(bytes[offset + 2]) * 255 / alpha)

            let maximum = max(red, max(green, blue))
            let minimum = min(red, min(green, blue))
            let brightness = CGFloat(maximum) / 255.0
            let saturation = maximum == 0 ? 0.0 : CGFloat(maximum - minimum) / CGFloat(maximum)

            guard brightness >= 0.04 else {
                continue
            }

            // 常见白底产品图中，接近白色且低饱和的背景不作为主题色。
            if ignoresNearWhite, brightness > 0.92, saturation < 0.12 {
                continue
            }

            // 每个通道压缩为 8 级，将相近颜色归入同一个分桶。
            let key = ((red >> 5) << 6) | ((green >> 5) << 3) | (blue >> 5)
            var bucket = buckets[key, default: ColorBucket()]
            bucket.count += 1
            bucket.redTotal += red
            bucket.greenTotal += green
            bucket.blueTotal += blue
            buckets[key] = bucket
        }

        return buckets
    }

    private static func candidates(from buckets: [Int: ColorBucket],
                                   maxCount: Int) -> [ColorCandidate] {
        let sortedBuckets = buckets.values.sorted {
            score(of: $0) > score(of: $1)
        }
        var result: [ColorCandidate] = []

        for bucket in sortedBuckets {
            let divisor = CGFloat(bucket.count * 255)
            let red = CGFloat(bucket.redTotal) / divisor
            let green = CGFloat(bucket.greenTotal) / divisor
            let blue = CGFloat(bucket.blueTotal) / divisor

            // 跳过视觉上过于接近的颜色，让多个候选色具备区分度。
            let isSimilar = result.contains {
                let redDifference = red - $0.red
                let greenDifference = green - $0.green
                let blueDifference = blue - $0.blue
                return redDifference * redDifference
                    + greenDifference * greenDifference
                    + blueDifference * blueDifference < 0.015
            }
            guard !isSimilar else {
                continue
            }

            result.append(ColorCandidate(color: UIColor(red: red,
                                                        green: green,
                                                        blue: blue,
                                                        alpha: 1.0),
                                         red: red,
                                         green: green,
                                         blue: blue))
            if result.count == maxCount {
                break
            }
        }

        return result
    }

    private static func score(of bucket: ColorBucket) -> CGFloat {
        let divisor = CGFloat(bucket.count * 255)
        let red = CGFloat(bucket.redTotal) / divisor
        let green = CGFloat(bucket.greenTotal) / divisor
        let blue = CGFloat(bucket.blueTotal) / divisor
        let maximum = max(red, max(green, blue))
        let minimum = min(red, min(green, blue))
        let saturation = maximum == 0 ? 0.0 : (maximum - minimum) / maximum

        // 以出现次数为主，并轻微提升高饱和颜色的候选优先级。
        return CGFloat(bucket.count) * (0.85 + saturation * 0.15)
    }
}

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
