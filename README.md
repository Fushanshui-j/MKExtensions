# MKFoundation

基础类型、文件和版本工具。支持 iOS 16 及以上，Swift Package 使用 Swift 工具链 6.2 及以上。

## 集成

### Swift Package Manager

在 Xcode 的 Add Package Dependencies 中输入 `https://github.com/Fushanshui-j/MKFoundation.git`，选择分支 `master`，将 `MKFoundation` 添加到 App Target。手写 Package.swift 时，分别加入以下两项。

```swift
// Package.dependencies
.package(url: "https://github.com/Fushanshui-j/MKFoundation.git", branch: "master")

// target.dependencies
.product(name: "MKFoundation", package: "MKFoundation")
```

### CocoaPods

```ruby
pod 'MKFoundation', :git => 'https://github.com/Fushanshui-j/MKFoundation.git', :branch => 'master'
```

执行 `pod install` 后打开工作区。两种方式任选其一。

## 运行示例

将 [Example/MKExample.swift](Example/MKExample.swift) 加入已有 UIKit 示例应用的 target。在 SceneDelegate 已创建 window 后、调用 makeKeyAndVisible() 前设置根控制器。

```swift
window?.rootViewController = MKFoundationExample()
```

重新打开页面，首次记录从 true 变为 false。版本比较应为 true，JSON 的 a 排在 z 前，用时显示 01:01:01，截断结果为“你好”。示例只写 demo.version。

## 版本升级引导

```swift
import MKFoundation

let version = MKVersion()
if version.isFirstLaunch || version.isUpdated {
    // 完成引导后调用。若用户中断且下次应继续展示，就先不写入。
    version.markCurrentVersion()
}
print(MKVersion.current, MKVersion.build)
print(MKVersion.compare("1.2", "1.2.0") == .orderedSame)
```

默认从主 Bundle 读取营销版本和构建号。实例的 previous 每次读取 UserDefaults 中的 STORED_VERSION，标记后立即变化。首次表示没有记录，降级单独用 isDowngraded 判断。可通过 init(version:defaults:key:) 隔离测试和不同账户。比较仅支持点分十进制版本，缺失段补零，不解析 beta。

## 用 .mk 处理数据

```swift
import Foundation
import MKFoundation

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

## 从模型到请求参数

```swift
import Foundation
import MKFoundation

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

需要演示升级时，把 Example 中的版本从 1.10 改为 1.11，在 `markCurrentVersion()` 之前读取 `isUpdated`。只改变构建号不会触发营销版本升级。
