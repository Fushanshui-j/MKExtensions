import UIKit
import SwiftUI
import MKExtensions

final class MKUIKitExample: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        let title = UILabel(text: "点击切换边框", textColor: .label, font: .appSemibold24)
        let card = UIButton(type: .system)
        card.setTitle("虚线", for: .normal)
        card.titleLabel?.font = .appMedium18
        card.mk.cornerRadius = 14
        card.mk.setDashedBorder(color: .systemBlue, lineWidth: 2)
        card.heightAnchor.constraint(equalToConstant: 88).isActive = true
        card.addAction(UIAction { [weak card] _ in
            guard let card else { return }
            card.isSelected.toggle()
            if card.isSelected {
                card.mk.removeDashedBorder()
                card.mk.setLinearGradientBorder(colors: [.systemPink, .systemBlue],
                                                direction: .leftToRight, lineWidth: 3)
                card.setTitle("渐变", for: .normal)
            } else {
                card.mk.removeLinearGradientBorder()
                card.mk.setDashedBorder(color: .systemBlue, lineWidth: 2)
                card.setTitle("虚线", for: .normal)
            }
            card.mk.shake()
        }, for: .touchUpInside)
        let sample = UIHostingController(rootView: VStack {
            Text("SwiftUI Regular").font(.appRegular14)
            Text("SwiftUI Medium").font(.appMedium18)
            Text("SwiftUI Semibold").font(.appSemibold24)
        })
        addChild(sample)
        let stack = UIStackView(arrangedSubviews: [title, card, sample.view])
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
