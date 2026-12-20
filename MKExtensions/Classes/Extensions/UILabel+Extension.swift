import UIKit

public extension UILabel {
    convenience init(text: String? = nil,
                            textColor: UIColor? = nil,
                            font: UIFont? = nil,
                            numberOfLines: Int = 1,
                            textAlignment: NSTextAlignment = .natural) {
        self.init()
        self.text = text
        self.textColor = textColor
        self.font = font
        self.numberOfLines = numberOfLines
        self.textAlignment = textAlignment
    }

    convenience init(attributedText: NSAttributedString? = nil,
                            numberOfLines: Int = 1,
                            textAlignment: NSTextAlignment = .natural) {
        self.init()
        self.attributedText = attributedText
        self.numberOfLines = numberOfLines
        self.textAlignment = textAlignment
    }

}
