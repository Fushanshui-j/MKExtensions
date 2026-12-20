import UIKit
import SwiftUI
import MKExtensions

final class MKExtensionsExample: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "字体与边框"
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "数据工具", primaryAction: UIAction { [weak self] _ in
            self?.navigationController?.pushViewController(MKWrappersExample(), animated: true)
        })
        view.backgroundColor = .systemBackground
        let title = UILabel(text: "点击切换边框", textColor: .label, font: .appSemibold(ofSize: 24))
        let card = UIButton(type: .system)
        card.setTitle("虚线", for: .normal)
        card.titleLabel?.font = .appMedium(ofSize: 18.5)
        card.layer.cornerRadius = 14
        card.setDashedBorder(color: .systemBlue, lineWidth: 2)
        card.heightAnchor.constraint(equalToConstant: 88).isActive = true
        card.addAction(UIAction { [weak card] _ in
            guard let card else { return }
            card.isSelected.toggle()
            if card.isSelected {
                card.removeDashedBorder()
                card.setLinearGradientBorder(colors: [.systemPink, .systemBlue],
                                                direction: .leftToRight, lineWidth: 3)
                card.setTitle("渐变", for: .normal)
            } else {
                card.removeLinearGradientBorder()
                card.setDashedBorder(color: .systemBlue, lineWidth: 2)
                card.setTitle("虚线", for: .normal)
            }
        }, for: .touchUpInside)
        let version = MKVersion(version: "1.10", key: "demo.version")
        let first = version.isFirstLaunch
        version.markCurrentVersion()
        let details = UILabel()
        details.numberOfLines = 0
        details.text = """
        首次记录：\(first)
        已记录：\(version.previous)
        1.10 大于 1.2：\(MKVersion.compare("1.10", "1.2") == .orderedDescending)
        用时：\(String(formatDuration: 3661))
        """
        let sample = UIHostingController(rootView: VStack {
            Text("SwiftUI Regular").font(.appRegular(ofSize: 14.5))
            Text("SwiftUI Medium").font(.appMedium(ofSize: 18.5))
            Text("SwiftUI Semibold").font(.appSemibold(ofSize: 24))
        })
        sample.sizingOptions = .intrinsicContentSize
        addChild(sample)
        let stack = UIStackView(arrangedSubviews: [title, card, sample.view, details])
        stack.axis = .vertical
        stack.spacing = 20
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        sample.didMove(toParent: self)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor),
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}
