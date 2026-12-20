import Foundation

public extension String {
    init(formatDuration seconds: Int) {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        let remainingSeconds = seconds % 60
        var str = ""
        if hours > 0 {
            str = String(format: "%02d:%02d:%02d", hours, minutes, remainingSeconds)
        } else {
            str = String(format: "%02d:%02d", minutes, remainingSeconds)
        }

        self.init(str)
    }
}
