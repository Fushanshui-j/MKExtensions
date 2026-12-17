import UIKit

// MARK: - inits
public extension UIButton {
    convenience init(title: String? = nil,
                     titleColor: UIColor? = nil,
                     font: UIFont? = nil,
                     image: UIImage? = nil,
                     backgroundImage: UIImage? = nil) {
        self.init()
        self.titleLabel?.font = font
        self.setTitle(title, for: .normal)
        self.setTitleColor(titleColor, for: .normal)
        self.setImage(image, for: .normal)
        self.setBackgroundImage(backgroundImage, for: .normal)
    }

    /// 使用iOS15的新API创建 UIButton，使用此方法创建按钮后，titleEdgeInsets、imageEdgeInsets 、titleRect、imageRect 等过期的属性和方法将失效
    /// - Parameters:
    ///   - config: 用于定义按钮外观和部分行为的配置对象。通过它，你可以在不创建自定义子类的情况下，直接设置按钮的标题、图像、背景颜色、字号等属性。默认 .plain()
    ///   - title: 标题
    ///   - titleColor: 标题颜色
    ///   - titleFont: 标题字体
    ///   - titlePadding: title和subtitle的间距
    ///   - titleAlignment: 标题对齐方式
    ///   - subtitle: 子标题
    ///   - subtitleColor: 子标题颜色
    ///   - subtitleFont: 子标题字体
    ///   - image: 图片
    ///   - imagePlacement: image 的位置
    ///   - imagePadding: 图片和标题的间距
    ///   - backgroundImage: 背景图片
    ///   - contentInsets: 按钮内容的边距。默认  .zero
    ///   - configurationUpdateHandler: 当 config.automaticallyUpdatesConfiguration 为 true 时，按钮的状态改变时会自动回调 configurationUpdateHandler；否则需要手动调用 setNeedsUpdateConfiguration 来请求更新回调 configurationUpdateHandler；
    @available(iOS 15.0, *)
    convenience init(_ config: UIButton.Configuration,
                     title: String? = nil,
                     titleColor: UIColor? = nil,
                     titleFont: UIFont? = nil,
                     titlePadding: CGFloat = 2,
                     titleAlignment: UIButton.Configuration.TitleAlignment = .automatic,
                     subtitle: String? = nil ,
                     subtitleColor: UIColor? = nil,
                     subtitleFont: UIFont? = nil,
                     image: UIImage? = nil,
                     imagePlacement: NSDirectionalRectEdge = .leading,
                     imagePadding: CGFloat = 2,
                     backgroundImage: UIImage? = nil,
                     contentInsets: NSDirectionalEdgeInsets? = nil,
                     configurationUpdateHandler: UIButton.ConfigurationUpdateHandler? = nil) {
        var config = config
        // 设置 title
        config.title = title
        config.titlePadding = titlePadding
        config.titleAlignment = titleAlignment
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attrs in
            var attrs = attrs
            if let titleColor = titleColor {
                attrs.foregroundColor = titleColor
            }
            if let titleFont = titleFont {
                attrs.font = titleFont
            }
            return attrs
        }

        // 设置 subtitle
        config.subtitle = subtitle
        config.subtitleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attrs in
            var attrs = attrs
            if let subtitleColor = subtitleColor {
                attrs.foregroundColor = subtitleColor
            }
            if let subtitleFont = subtitleFont {
                attrs.font = subtitleFont
            }
            return attrs
        }

        // 设置 image
        config.image = image
        config.imagePlacement = imagePlacement
        config.imagePadding = imagePadding

        // 设置 background
        var background = UIBackgroundConfiguration.clear() // 从透明背景开始
        background.backgroundColor = .clear // 确保透明
        background.image = backgroundImage
        background.imageContentMode = .scaleToFill
        config.background = background

        // 移除内容内边距
        if let contentInsets {
            config.contentInsets = contentInsets
        }

        self.init(configuration: config)
        self.configurationUpdateHandler = configurationUpdateHandler
    }

    /// 使用iOS15的新API创建 UIButton,设置其title相关
    @available(iOS 15.0, *)
    func setTitle(_ title: String? = nil, titleColor: UIColor? = nil, titleFont: UIFont? = nil) {
        var config = self.configuration

        if let title = title {
            config?.title = title
        }

        // 1. 获取现有的转换器（如果有的话）
        let oldTransformer = config?.titleTextAttributesTransformer

        // 2. 创建新的转换器，它会先应用旧转换，再应用新修改
        config?.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attrs in
            // 先应用旧的转换（如果有）
            var newAttrs = oldTransformer?(attrs) ?? attrs

            // 再按需应用新的颜色和字体修改
            if let titleColor = titleColor {
                newAttrs.foregroundColor = titleColor
            }
            if let titleFont = titleFont {
                newAttrs.font = titleFont
            }
            return newAttrs
        }

        self.configuration = config
    }

    /// 使用iOS15的新API创建 UIButton,设置其attributedTitle相关
    @available(iOS 15.0, *)
    func setAttributedTitle(_ attributedTitle: AttributedString?) {
        var config = self.configuration
        config?.attributedTitle = attributedTitle
        self.configuration = config
    }

    /// 使用iOS15的新API创建 UIButton,设置其subtitle相关
    @available(iOS 15.0, *)
    func setSubtitle(_ subtitle: String? = nil, subtitleColor: UIColor? = nil, subtitleFont: UIFont? = nil) {
        var config = self.configuration

        if let subtitle = subtitle {
            config?.subtitle = subtitle
        }

        // 1. 获取现有的转换器（如果有的话）
        let oldTransformer = config?.subtitleTextAttributesTransformer

        // 2. 创建新的转换器，它会先应用旧转换，再应用新修改
        config?.subtitleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attrs in
            // 先应用旧的转换（如果有）
            var newAttrs = oldTransformer?(attrs) ?? attrs

            // 再按需应用新的颜色和字体修改
            if let subtitleColor = subtitleColor {
                newAttrs.foregroundColor = subtitleColor
            }
            if let subtitleFont = subtitleFont {
                newAttrs.font = subtitleFont
            }
            return newAttrs
        }

        self.configuration = config
    }

    /// 使用iOS15的新API创建 UIButton,设置其attributedSubtitle相关
    @available(iOS 15.0, *)
    func setAttributedSubtitle(_ attributedSubtitle: AttributedString?) {
        var config = self.configuration
        config?.attributedSubtitle = attributedSubtitle
        self.configuration = config
    }

    /// 使用iOS15的新API创建 UIButton,设置其Image
    @available(iOS 15.0, *)
    func setImage(_ image: UIImage?) {
        var config = self.configuration
        config?.image = image
        self.configuration = config
    }

    /// 使用iOS15的新API创建 UIButton,设置其backgroundImage
    @available(iOS 15.0, *)
    func setBackgroundImage(_ backgroundImage: UIImage?) {
        // 设置 background
        var config = self.configuration
        if var background = config?.background {
            background.image = backgroundImage
            config?.background = background
        } else {
            var background = UIBackgroundConfiguration.clear() // 从透明背景开始
            background.backgroundColor = .clear // 确保透明
            background.image = backgroundImage
            background.imageContentMode = .scaleToFill
            config?.background = background
        }
        self.configuration = config
    }
}

@MainActor private var buttonActivityIndicatorKey: Void?
@MainActor private var buttonShowIndicatoringKey: Void?
public extension UIButton {

    var activityIndicatorView: UIActivityIndicatorView? {
        get { objc_getAssociatedObject(self, &buttonActivityIndicatorKey) as? UIActivityIndicatorView }
        set { objc_setAssociatedObject(self, &buttonActivityIndicatorKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }

    /// 活动指示器是否正在显示
    var showIndicatoring: Bool {
        get {
            if let value = objc_getAssociatedObject(self, &buttonShowIndicatoringKey) as? Bool {
                return value
            }
            return false
        }
        set { objc_setAssociatedObject(self, &buttonShowIndicatoringKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }

    /// 显示活动指示器
    /// - Parameters:
    ///   - hideTitle: 是否隐藏按钮标题
    ///   - hideImage: 是否隐藏按钮图像
    func showActivityIndicator(hideTitle: Bool = false, hideImage: Bool = false) {
        showIndicatoring = true

        if activityIndicatorView == nil {
            let activityIndicatorView = UIActivityIndicatorView(style: .medium)
            self.activityIndicatorView = activityIndicatorView
            activityIndicatorView.startAnimating()
            if let titleLabel = self.titleLabel {
                insertSubview(activityIndicatorView, aboveSubview: titleLabel)
            } else if let imageView = self.imageView {
                insertSubview(activityIndicatorView, aboveSubview: imageView)
            } else {
                addSubview(activityIndicatorView)
            }
            activityIndicatorView.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                activityIndicatorView.centerXAnchor.constraint(equalTo: self.centerXAnchor),
                activityIndicatorView.centerYAnchor.constraint(equalTo: self.centerYAnchor)
            ])

        } else {
            activityIndicatorView?.isHidden = false
            activityIndicatorView?.startAnimating()
        }

        // 保证 activityIndicatorView 永远显示在最上面
        activityIndicatorView?.layer.zPosition = 10

        titleLabel?.isHidden = hideTitle
        imageView?.isHidden = hideImage
    }

    /// 隐藏活动指示器
    func hideActivityIndicator() {
        showIndicatoring = false

        activityIndicatorView?.stopAnimating()
        activityIndicatorView?.isHidden = true

        titleLabel?.isHidden = false
        imageView?.isHidden = false
    }
}

// MARK: - 圆角与描边
public extension UIButton {
    /// 把 `layer` 上的圆角与描边同步到 `configuration.background`。
    ///
    /// configuration 按钮的背景由 `UIBackgroundConfiguration` 绘制，`layer` 上的
    /// 圆角与描边无法作用于它，因此设置完外观后需要额外写入配置，
    /// 由 `MKCornerStyleCompatible` 的默认实现负责调用。
    func syncCornerStyleToConfigurationBackground() {
        guard var configuration else { return }

        var background = configuration.background
        var needsUpdate = false

        if background.cornerRadius != layer.cornerRadius {
            background.cornerRadius = layer.cornerRadius
            needsUpdate = true
        }

        let strokeColor = layer.borderColor.map { UIColor(cgColor: $0) }
        if background.strokeColor != strokeColor {
            background.strokeColor = strokeColor
            needsUpdate = true
        }

        if background.strokeWidth != layer.borderWidth {
            background.strokeWidth = layer.borderWidth
            needsUpdate = true
        }

        guard needsUpdate else { return }
        configuration.background = background
        self.configuration = configuration
    }
}
