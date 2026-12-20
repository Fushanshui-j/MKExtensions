import Foundation

public extension MKWrapper where Base == Date {
    /// 当前毫秒级时间戳
    static var currentMillisecondsTimestamp: TimeInterval {
        let milliseconds = Date().timeIntervalSince1970 * 1_000
        return milliseconds
    }

    /// 当前微秒级时间戳
    static var currentMicrosecondTimestamp: TimeInterval {
        let microseconds = Date().timeIntervalSince1970 * 1_000_000
        return microseconds
    }
}
