import UIKit
import CoreImage

enum MKImageColorAnalyzer {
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
