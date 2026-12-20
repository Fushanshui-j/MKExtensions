# MKExtensions

基础类型、文件、版本工具、UIKit 控件、图片和 SwiftUI 字体扩展。支持 iOS 16 及以上，Swift Package 使用 Swift 工具链 6.2 及以上。

[集成](#集成) · [快速开始](#快速开始) · [公开接口](#公开接口) · [运行示例](#运行示例) · [常见问题](#常见问题)

## 集成

### Swift Package Manager

在 Xcode 的 Add Package Dependencies 中输入 `https://github.com/Fushanshui-j/MKExtensions.git`，选择分支 `master`，将 `MKExtensions` 添加到 App Target。手写 Package.swift 时，分别加入以下两项。

```swift
// Package.dependencies
.package(url: "https://github.com/Fushanshui-j/MKExtensions.git", branch: "master")

// target.dependencies
.product(name: "MKExtensions", package: "MKExtensions")
```

### CocoaPods

```ruby
pod 'MKExtensions', :git => 'https://github.com/Fushanshui-j/MKExtensions.git', :branch => 'master'
```

执行 `pod install` 后打开工作区。两种方式任选其一。

## 快速开始

把下面这段放进页面里就能看到效果。完整交互见 [示例源码](Example/MKExtensions/MKExtensionsExample.swift)。

```swift
window?.rootViewController = MKWrappersExample()
```

## 公开接口

### 示例一 · MKWrapper 扩展

将 [Example/MKWrappersExample.swift](Example/MKWrappersExample.swift) 加入已有 UIKit 示例应用的 target。在 SceneDelegate 已创建 window 后、调用 makeKeyAndVisible() 前设置根控制器。

```swift
window?.rootViewController = MKWrappersExample()
```

检查蓝色文本中 JSON 的 a 是否排在 z 前、截断结果是否为“你好”，以及文件大小是否按系统区域格式化。示例通过 UIColor.hexString 设置文字颜色，通过 .mk 调用字典、字符串和整数扩展。

### 版本升级引导

```swift
import MKExtensions

let version = MKVersion()
if version.isFirstLaunch || version.isUpdated {
    // 完成引导后调用。若用户中断且下次应继续展示，就先不写入。
    version.markCurrentVersion()
}
print(MKVersion.current, MKVersion.build)
print(MKVersion.compare("1.2", "1.2.0") == .orderedSame)
```

默认从主 Bundle 读取营销版本和构建号。实例的 previous 每次读取 UserDefaults 中的 STORED_VERSION，标记后立即变化。首次表示没有记录，降级单独用 isDowngraded 判断。可通过 init(version:defaults:key:) 隔离测试和不同账户。比较仅支持点分十进制版本，缺失段补零，不解析 beta。

### 用 .mk 处理数据

```swift
import Foundation
import MKExtensions

let file = URL(fileURLWithPath: "exports/report.pdf".mk.appendDocumentDir)
print(file.mk.fileSizeString ?? "文件不可读")
print(Date.mk.currentMillisecondsTimestamp)
let payload: [String: Any] = ["z": [1, 2], "a": true]
let json = try payload.mk.sortedJSONString()
print(json.mk.base64Encode.mk.base64Decode)
print("你好Swift".mk.truncate(maxBytes: 6))
```

- 文件大小读取失败返回 nil。isLocalURL 只看 file 协议，isLocalFileURL 还检查应用目录。后者不用于权限校验。
- sortedJSONString() 要求 JSON 兼容值，不能编码时抛错。它不保证与自定义签名算法的字节序列一致。
- 字节截断按完整 Character 保留前缀。urlEncoded 用于查询参数，urlDecoded 会把加号还原为空格。
- Bundle.mk.appDisplayName、Bundle.mk.bundleIdentifier 读取主应用信息。Encodable.toDictionary() 适合顶层为对象的模型。
- Timer.mk.scheduledTimer 在主 RunLoop 注册。可调用 timer.mk.pauseTimer()、timer.mk.resumeTimer(delay: 1)，退出页面时调用 timer.invalidate()，闭包捕获页面用 weak。

自定义类型可以遵守 MKCompatible（类）或 MKCompatibleValue（值类型），再为 MKWrapper where Base == 自己的类型添加方法。

### 从模型到请求参数

```swift
import Foundation
import MKExtensions

struct Search: Encodable {
    let page: Int
    let query: String
}

func requestJSON() throws -> String? {
    guard let fields = Search(page: 1, query: "蓝色").toDictionary() else { return nil }
    return try fields.mk.sortedJSONString()
}
```

`toDictionary()` 使用默认 JSONEncoder。顶层数组、单值或编码失败都会返回 nil。需要保留具体错误或自定义日期策略时，直接使用 JSONEncoder。`sortedJSONString()` 则会向调用方抛出序列化错误。

### 版本判断顺序

| 已记录 | 当前 | 判断结果 |
| --- | --- | --- |
| 空 | 1.0 | `isFirstLaunch` 为 true |
| 1.2 | 1.10 | `isUpdated` 为 true |
| 1.2.0 | 1.2 | 升级与降级均为 false |
| 2.0 | 1.9 | `isDowngraded` 为 true |

需要演示升级时，把 MKExtensionsExample 中的版本从 1.10 改为 1.11，在 `markCurrentVersion()` 之前读取 `isUpdated`。只改变构建号不会触发营销版本升级。

### 示例二 · 原生类型扩展与版本工具

右上角「数据工具」会打开另一个页面。请同时将 [MKExtensionsExample.swift](Example/MKExtensionsExample.swift) 和 [MKWrappersExample.swift](Example/MKWrappersExample.swift) 加入已有 UIKit 示例应用的 target。在 SceneDelegate 已创建 window 后、调用 makeKeyAndVisible() 前设置根控制器。

```swift
window?.rootViewController = UINavigationController(rootViewController: MKExtensionsExample())
```

点击卡片，在蓝色虚线与双色渐变之间切换。下面三行是嵌入 UIKit 的 SwiftUI 字体。旋转屏幕后检查边框是否跟随卡片宽度。用时应显示 01:01:01。首次记录版本后重新打开页面，首次标记变为 false。示例只写 demo.version。

### UIKit 与 SwiftUI 共用字体

```swift
import UIKit
import SwiftUI
import MKExtensions

let label = UILabel(text: "标题", textColor: .label, font: .appSemibold24)
let subtitle = Text("副标题").font(.appMedium16)
let finePrint = UIFont.appRegular(ofSize: 12.5)
let regular = Font.appRegular(ofSize: 12.5)
let medium = Font.appMedium(ofSize: 16.5)
let semibold = Font.appSemibold(ofSize: 21.5)
```

| 字重 | UIKit 和 SwiftUI 属性范围 | 字体 |
| --- | --- | --- |
| 常规 | .appRegular1 … .appRegular100 | PingFangSC-Regular |
| 中黑 | .appMedium1 … .appMedium100 | PingFangSC-Medium |
| 半粗 | .appSemibold1 … .appSemibold100 | PingFangSC-Semibold |

每个整数点数都有属性。SwiftUI 的 Font 使用同名 UIFont 构造。字体缺失时回退系统字体。这些是固定点数，需要动态字体时可以使用 UIFontMetrics.default.scaledFont(for:)。

### 视图装饰

```swift
import UIKit
import MKExtensions

let card = UIView()
card.mk.cornerRadius = 12
card.mk.setDashedBorder(color: UIColor.hexString("#3182CE"), lineWidth: 2)
card.mk.removeDashedBorder()
card.mk.setLinearGradientBorder(colors: [.systemPink, .systemBlue],
                                direction: .leftToRight, lineWidth: 2)
```

自定义渐变图层时，可将 `MKGradientDirection` 的 `startPoint` 和 `endPoint` 直接赋给 `CAGradientLayer` 的同名属性。

同类边框重复设置会更新已有图层。两种边框可以共存，切换样式时先移除上一种。渐变至少传两种颜色。支持 topToBottom、leftToRight、upleftToLowright 和 uprightToLowleft。也可以在 UIView 上指定 startPoint、endPoint。

### 其他常用操作

| 需求 | 入口 |
| --- | --- |
| 旋转与停止 | view.mk.startRotating()、view.mk.stopRotating() |
| 心跳、抖动 | view.mk.startHeartbeat()、view.mk.stopHeartbeat()、view.mk.shake() |
| 截图与取色 | view.mk.snapshotImage()、image.mk.dominantColors(maxCount: 3) |
| 限制 JPEG 大小 | image.mk.compressImage(maxSizeKB: 200)，失败返回 nil |
| 文本高度 | "标题".mk.height(thatFitsWidth: 120, font: .appRegular16) |
| 按钮加载 | button.showActivityIndicator()、button.hideActivityIndicator() |

在主线程操作视图。截图前完成布局，阴影需避免被父视图裁剪。displayMode 仅记录通过 .mk.push 和 .mk.present 发起的导航。

### 示例中的三个关键步骤

1. `card.layer.cornerRadius = 14` 设置控件圆角，未指定边框圆角时边框跟随宿主。布局交给 Auto Layout，边框图层不占用布局空间。
2. 选择渐变时先删除虚线，再添加渐变。若复用 cell 时某条数据不需要边框，需要同时清除旧边框，避免继承上一条数据的样式。
3. `UIHostingController` 作为子控制器显示三行 SwiftUI 文本。直接在 SwiftUI 页面用 `.font(.appMedium18)` 即可，无需手动创建宿主。

### 可复用卡片

```swift
import UIKit
import MKExtensions

@MainActor
func configure(_ card: UIView, selected: Bool) {
    card.mk.removeDashedBorder()
    card.mk.removeLinearGradientBorder()
    if selected {
        card.mk.setLinearGradientBorder(colors: [.systemOrange, .systemRed],
                                        direction: .leftToRight, lineWidth: 2)
    } else {
        card.mk.setDashedBorder(color: .separator, style: .dotted(spacing: 4))
    }
}
```

`UIColor.hexString("#3182CE", 0.5)` 的透明度单独传入，支持三位或六位 RGB，无法解析时返回透明色。

## 运行示例

```bash
git clone https://github.com/Fushanshui-j/MKExtensions.git
open MKExtensions/Example/MKExtensionsExample.xcodeproj
```

用支持 Swift 6.2 的 Xcode 打开[示例工程](Example/MKExtensionsExample.xcodeproj)，选择 **MKExtensionsExample** 和 iOS 16 或更高版本的 iPhone 模拟器，按 **⌘R**。工程直接引用仓库内的组件源码。首次解析第三方依赖时需要联网，真机运行还需选择签名团队。

[查看完整示例源码](Example/MKExtensions/Example.swift) · 集成到已有 App 时，只需参考页面和调用逻辑，保留自己项目的 App 入口。

<img src="Docs/Example.jpg" width="280" alt="MKExtensions 示例在 iPhone 模拟器中的运行效果">

### 操作步骤与预期结果

入口用一个导航控制器串起两份示例，运行时只需安装 MKExtensions 一个产品。

| 页面 | 可操作的示例 | 源码 |
| --- | --- | --- |
| 字体与边框 | 点击卡片切换边框，比较三种 SwiftUI 字重与 UIKit 标题，观察本地版本记录 | [MKExtensionsExample.swift](Example/MKExtensions/MKExtensionsExample.swift) |
| 数据工具 | 点击右上角查看 JSON 排序、UTF-8 截断和字节数格式化 | [MKWrappersExample.swift](Example/MKExtensions/MKWrappersExample.swift) |

`UIColor.hexString` 支持三位或六位 RGB，例如 `"#369"`、`"336699"` 和 `"0x336699"`。前缀也可以用 `0X`。无效输入返回透明色。

查找实现时，直接在系统类型上调用的成员放在 [Extensions](MKExtensions/Classes/Extensions)，需要 `.mk` 的成员放在 [MKWrappers](MKExtensions/Classes/MKWrappers)。例如 `UIColor.hexString("#3182CE")` 直接创建颜色，`"你好Swift".mk.truncate(maxBytes: 6)` 则走字符串包装器。

CocoaPods 示例打开 `Example/MKExtensions.xcworkspace`。Swift Package Manager 示例打开 `Example/MKExtensionsExample.xcodeproj`。

## 常见问题

示例默认使用本地路径集成。改到业务工程时，按上面的集成方式选择 Swift Package Manager 或 CocoaPods，两种方式不要同时引入同一组件。

