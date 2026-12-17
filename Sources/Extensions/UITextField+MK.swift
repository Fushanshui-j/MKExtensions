import UIKit

public extension UITextField {
    convenience init(placeholder: String = "",
                            placeholderColor: UIColor? = nil,
                            textColor: UIColor? = nil,
                            font: UIFont? = nil,
                            returnKeyType: UIReturnKeyType = .default,
                            keyboardType: UIKeyboardType = .default) {
        self.init()
        var placeholderAttributes = [NSAttributedString.Key: Any]()
        placeholderAttributes[.font] = font
        placeholderAttributes[.foregroundColor] = placeholderColor
        self.attributedPlaceholder = NSAttributedString(string: placeholder, attributes: placeholderAttributes)
        self.textColor = textColor
        self.font = font
        self.returnKeyType = returnKeyType
        self.keyboardType = keyboardType
    }

    func setAttributedPlaceholder(_ placeholder: String?, font: UIFont?, color: UIColor?) {
        if let placeholder = placeholder {
            var attributes = [NSAttributedString.Key: Any]()
            attributes[.font] = font
            attributes[.foregroundColor] = color
            self.attributedPlaceholder = NSAttributedString(string: placeholder, attributes: attributes)
        } else {
            self.attributedPlaceholder = nil
        }
    }
}
