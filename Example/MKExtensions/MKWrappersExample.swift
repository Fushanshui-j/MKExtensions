import UIKit
import MKExtensions

final class MKWrappersExample: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        let label = UILabel()
        label.textColor = UIColor.hexString("#3182CE")
        label.numberOfLines = 0
        let payload: [String: Any] = ["z": 2, "a": true]
        let json = (try? payload.mk.sortedJSONString()) ?? "编码失败"
        label.text = """
        JSON：\(json)
        字节截断：\("你好Swift".mk.truncate(maxBytes: 6))
        大小：\(Int(4096).mk.fileSizeString)
        """
        label.frame = view.bounds.insetBy(dx: 24, dy: 0)
        label.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(label)
    }
}
