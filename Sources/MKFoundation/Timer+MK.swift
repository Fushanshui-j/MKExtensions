import Foundation

public extension MKWrapper where Base == Timer {
    // 避免循环引用的中间层
    private class TimerTarget: NSObject {
        weak var timer: Timer?
        weak var target: AnyObject?
        var selector: Selector?
        var block: ((Timer) -> Void)?

        @objc func updateTimer(_ timer: Timer) {
            if let block = block {
                block(timer)
            } else {
                if let target = target, let selector = selector {
                    target.performSelector(onMainThread: selector, with: timer, waitUntilDone: false)
                } else {
                    if let myTimer = self.timer {
                        myTimer.invalidate()
                        self.timer = nil
                    }
                }
            }
        }
    }

    /// 暂停时钟
    func pauseTimer() {
        if base.isValid == false { return }
        base.fireDate = Date.distantFuture
    }

    /// 启动时钟
    /// - Parameters:
    ///   - delay: 延迟启动秒数
    ///   - completion: 延迟后开始启动时钟的回调
    func resumeTimer(delay: TimeInterval = 0, completion: (@MainActor () -> Void)? = nil) {
        if base.isValid == false { return }
        base.fireDate = Date(timeIntervalSinceNow: delay)
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            completion?()
        }
    }

    /// 创建一个避免循环引用的 Timer
    /// - Parameters:
    ///   - timeInterval: 时间间隔
    ///   - target: target
    ///   - selector: Selector
    ///   - userInfo: 参数信息
    ///   - repeats: 是否循环
    ///   - runLoopMode: runLoopMode
    /// - Returns: Timer
    static func scheduledTimer(timeInterval: TimeInterval,
                                      target: AnyObject,
                                      selector: Selector,
                                      userInfo: Any? = nil,
                                      repeats: Bool = true,
                                      runLoopMode: RunLoop.Mode = .default) -> Timer {
        let targetTimer = TimerTarget()
        targetTimer.target = target
        targetTimer.selector = selector

        let timer = Base.init(timeInterval: timeInterval,
                                        target: targetTimer,
                                        selector: #selector(targetTimer.updateTimer(_:)),
                                        userInfo: userInfo,
                                        repeats: repeats)
        RunLoop.main.add(timer, forMode: runLoopMode)

        targetTimer.timer = timer
        return timer
    }

    /// 创建一个以闭包回调的 Timer
    /// - Parameters:
    ///   - timeInterval: 时间间隔
    ///   - repeats: 是否循环
    ///   - runLoopMode: runLoopMode
    ///   - block: 回调函数
    /// - Returns: Timer
    static func scheduledTimer(timeInterval: TimeInterval,
                                      repeats: Bool = true,
                                      runLoopMode: RunLoop.Mode = .default,
                                      block: @escaping (Timer) -> Void) -> Timer {
        let targetTimer = TimerTarget()
        targetTimer.block = block

        let timer = Base.init(timeInterval: timeInterval,
                                        target: targetTimer,
                                        selector: #selector(targetTimer.updateTimer(_:)),
                                        userInfo: nil,
                                        repeats: repeats)
        RunLoop.main.add(timer, forMode: runLoopMode)

        targetTimer.timer = timer
        return timer
    }
}
