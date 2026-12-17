import UIKit

public extension UINavigationController {
    var rootViewController: UIViewController? { viewControllers.first }
}
