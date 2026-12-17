import UIKit
import MKFoundation

final class MKFoundationExample: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        let label = UILabel()
        label.numberOfLines = 0
        let payload: [String: Any] = ["z": 2, "a": true]
        let version = MKVersion(version: "1.10", key: "demo.version")
        let first = version.isFirstLaunch
        version.markCurrentVersion()
        let json = (try? payload.mk.sortedJSONString()) ?? "编码失败"
        label.text = """
        首次记录：\(first)
        已记录：\(version.previous)
        1.10 大于 1.2：\(MKVersion.compare("1.10", "1.2") == .orderedDescending)
        JSON：\(json)
        用时：\(String(formatDuration: 3661))
        字节截断：\("你好Swift".mk.truncate(maxBytes: 6))
        大小：\n\(Int(4096).mk.fileSizeString)
        """
        label.frame = view.bounds.insetBy(dx: 24, dy: 0)
        label.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(label)
    }
}
