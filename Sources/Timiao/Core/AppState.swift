import Combine
import Foundation

enum TimerPhase: Equatable {
    case setting
    case running
    case paused
}

@MainActor
final class AppState: ObservableObject {
    private enum Keys {
        static let volume = "Timiao.Volume"
        static let language = "Timiao.Language"
        static let alwaysOnTop = "Timiao.AlwaysOnTop"
        static let lastInputSeconds = "Timiao.LastInputSeconds"
    }

    @Published var phase: TimerPhase = .setting
    @Published var minuteText: String = "00"
    @Published var secondText: String = "00"
    @Published var remainingSeconds: Int = 0
    @Published var totalSeconds: Int = 0
    @Published var isCompleted: Bool = false

    @Published var isSettingsOpen: Bool = false
    @Published var isLanguageMenuOpen: Bool = false

    @Published var volume: Int {
        didSet {
            let clamped = max(0, min(100, volume))
            if clamped != volume {
                volume = clamped
                return
            }
            UserDefaults.standard.set(volume, forKey: Keys.volume)
            AudioSystem.shared.setVolume(volume)
        }
    }

    @Published var language: AppLanguage {
        didSet {
            UserDefaults.standard.set(language.rawValue, forKey: Keys.language)
            onStatusChanged?()
        }
    }

    @Published var alwaysOnTop: Bool {
        didSet {
            UserDefaults.standard.set(alwaysOnTop, forKey: Keys.alwaysOnTop)
            onAlwaysOnTopChanged?(alwaysOnTop)
        }
    }

    // Callbacks wired to AppDelegate / WindowManager
    var onTimerCompleted: (() -> Void)?
    var onCloseNotifications: (() -> Void)?
    var onStatusChanged: (() -> Void)?
    var onAlwaysOnTopChanged: ((Bool) -> Void)?
    var onMinimizeToMenuBar: (() -> Void)?
    var onQuitApp: (() -> Void)?

    private var timer: Timer?
    private var targetEndDate: Date?

    init() {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: Keys.volume) != nil {
            self.volume = defaults.integer(forKey: Keys.volume)
        } else {
            self.volume = 100
        }

        if let rawLang = defaults.string(forKey: Keys.language),
           let parsed = AppLanguage(rawValue: rawLang) {
            self.language = parsed
        } else {
            self.language = .chinese
        }

        if defaults.object(forKey: Keys.alwaysOnTop) != nil {
            self.alwaysOnTop = defaults.bool(forKey: Keys.alwaysOnTop)
        } else {
            self.alwaysOnTop = true
        }

        let savedSeconds = defaults.integer(forKey: Keys.lastInputSeconds)
        if savedSeconds > 0 {
            self.totalSeconds = savedSeconds
            self.remainingSeconds = savedSeconds
            let mins = min(99, savedSeconds / 60)
            let secs = savedSeconds % 60
            self.minuteText = String(format: "%02d", mins)
            self.secondText = String(format: "%02d", secs)
        }

        AudioSystem.shared.setVolume(self.volume)
    }

    var formattedRemainingTime: String {
        let clamped = max(0, remainingSeconds)
        let mins = clamped / 60
        let secs = clamped % 60
        return String(format: "%02d:%02d", mins, secs)
    }

    var statusBarTimeText: String? {
        switch phase {
        case .setting:
            return nil
        case .running:
            return formattedRemainingTime
        case .paused:
            return "⏸ \(formattedRemainingTime)"
        }
    }

    // MARK: - Minute / Second Input Logic (exact parity with Easy Cat Timer)

    func parseTwoDigits(_ text: String) -> Int {
        let digits = text.filter { $0.isNumber }
        guard !digits.isEmpty else { return 0 }
        let trimmed = String(digits.prefix(2))
        return Int(trimmed) ?? 0
    }

    func adjustMinute(_ delta: Int) {
        var value = parseTwoDigits(minuteText) + delta
        if value < 0 {
            value = 99
        } else if value >= 100 {
            value = 0
        }
        value = max(0, min(99, value))
        minuteText = String(format: "%02d", value)
    }

    func adjustSecond(_ delta: Int) {
        var value = parseTwoDigits(secondText) + delta
        if value < 0 {
            value = 59
        } else if value >= 60 {
            value = 0
        }
        value = max(0, min(59, value))
        secondText = String(format: "%02d", value)
    }

    func sanitizeMinuteInput(_ raw: String) -> String {
        let filtered = String(raw.filter { $0.isNumber }.prefix(2))
        return filtered
    }

    func sanitizeSecondInput(_ raw: String) -> String {
        let filtered = String(raw.filter { $0.isNumber }.prefix(2))
        if let val = Int(filtered), val > 59 {
            return "59"
        }
        return filtered
    }

    // MARK: - Timer Lifecycle

    func startTimer() {
        let mins = max(0, min(99, parseTwoDigits(minuteText)))
        let secs = max(0, min(59, parseTwoDigits(secondText)))
        minuteText = String(format: "%02d", mins)
        secondText = String(format: "%02d", secs)

        let total = mins * 60 + secs
        totalSeconds = total
        remainingSeconds = total
        isCompleted = false
        UserDefaults.standard.set(total, forKey: Keys.lastInputSeconds)

        phase = .running
        onCloseNotifications?()
        startCountdownLoop()
        onStatusChanged?()
    }

    func togglePauseResume() {
        onCloseNotifications?()

        switch phase {
        case .running:
            // Snapshot exact remaining seconds before pausing
            if let endDate = targetEndDate {
                remainingSeconds = max(0, Int(ceil(endDate.timeIntervalSinceNow)))
            }
            stopCountdownLoop()
            phase = .paused
            onStatusChanged?()

        case .paused:
            phase = .running
            if remainingSeconds > 0 {
                startCountdownLoop()
            } else if !isCompleted {
                completeTimer()
            }
            onStatusChanged?()

        case .setting:
            break
        }
    }

    func resetToSetting() {
        stopCountdownLoop()
        isCompleted = false
        phase = .setting
        onCloseNotifications?()

        let mins = min(99, totalSeconds / 60)
        let secs = totalSeconds % 60
        minuteText = String(format: "%02d", mins)
        secondText = String(format: "%02d", secs)
        onStatusChanged?()
    }

    private func startCountdownLoop() {
        stopCountdownLoop()

        if remainingSeconds <= 0 {
            // Original behavior: if started at 00:00, completes after 1 second
            let oneShot = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: false) { [weak self] _ in
                Task { @MainActor in
                    self?.completeTimer()
                }
            }
            RunLoop.main.add(oneShot, forMode: .common)
            timer = oneShot
            return
        }

        targetEndDate = Date().addingTimeInterval(TimeInterval(remainingSeconds))

        let repeating = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.handleTick()
            }
        }
        repeating.tolerance = 0.05
        RunLoop.main.add(repeating, forMode: .common)
        timer = repeating
    }

    private func stopCountdownLoop() {
        timer?.invalidate()
        timer = nil
        targetEndDate = nil
    }

    private func handleTick() {
        guard phase == .running, let endDate = targetEndDate else { return }
        let left = max(0, Int(ceil(endDate.timeIntervalSinceNow)))
        if left != remainingSeconds {
            remainingSeconds = left
            onStatusChanged?()
        }
        if left <= 0 {
            completeTimer()
        }
    }

    private func completeTimer() {
        stopCountdownLoop()
        remainingSeconds = 0
        isCompleted = true
        onStatusChanged?()
        onTimerCompleted?()
    }
}
