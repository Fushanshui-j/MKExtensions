import UIKit

public enum MKViewControllerDisplayMode {
    case none
    case push
    case present
}

@MainActor private var viewControllerDisplayModeKey: Void?
@MainActor public extension MKWrapper where Base: UIViewController {
    /// UIViewController 的显示方式:none,push,present, 默认为 none.
    /// displayMode 需要调用自定义的 present 和 push 才有效,否则displayMode的值永远是 none
    var displayMode: MKViewControllerDisplayMode {
        get {
            return objc_getAssociatedObject(base, &viewControllerDisplayModeKey) as? MKViewControllerDisplayMode ?? .none
        }
        nonmutating set {
            objc_setAssociatedObject(base, &viewControllerDisplayModeKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }
}

@MainActor public extension MKWrapper where Base: UIViewController {
    /// present 方法.使 viewController 的 modalPresentationStyle 默认为 .fullScreen,使 displayMode 为 present
    func present(_ viewController: UIViewController,
                 modalPresentationStyle: UIModalPresentationStyle = .fullScreen,
                 animated: Bool = true,
                 completion: (() -> Void)? = nil) {

        if viewController is UINavigationController {
            (viewController as? UINavigationController)?.viewControllers.first?.mk.displayMode = .present
        } else {
            viewController.mk.displayMode = .present
        }

        viewController.modalPresentationStyle = modalPresentationStyle
        base.present(viewController, animated: animated, completion: completion)
    }

    /// push 方法, 使 displayMode 为 push
    func push(_ viewController: UIViewController,
              animated: Bool = true,
              completion: (() -> Void)? = nil) {
        guard let navigation = (base as? UINavigationController) ?? base.navigationController else { return }
        viewController.mk.displayMode = .push
        CATransaction.begin()
        CATransaction.setCompletionBlock(completion)
        navigation.pushViewController(viewController, animated: animated)
        CATransaction.commit()
    }

    /// 获取当前导航控制器中栈上的子控制器(使用 navigationController.push 的控制器)
    func stackController<T: UIViewController>(ofType type: T.Type) -> T? {
        for viewController in base.navigationController?.viewControllers ?? [] where viewController is T {
            return viewController as? T
        }
        return nil
    }

    /// 获取当前导航控制器中上一个栈上的子控制器(使用 navigationController.push 的控制器)
    var previousStackController: UIViewController? {
        return base.navigationController?.viewControllers.dropLast().last
    }

}
