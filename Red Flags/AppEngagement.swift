import Foundation
import UserNotifications

enum ReminderPreferences {
    static let enabledKey = "weeklyReminderEnabled"
    static let weekdayKey = "weeklyReminderWeekday"
    static let hourKey = "weeklyReminderHour"
    static let minuteKey = "weeklyReminderMinute"

    static let defaultWeekday = 1
    static let defaultHour = 19
    static let defaultMinute = 0
}

enum NotificationCoordinator {
    static let weeklyRequestIdentifier = "weekly-date-check-in"

    static func authorizationStatus() async -> UNAuthorizationStatus {
        await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
    }

    static func requestAuthorization() async throws -> Bool {
        try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
    }

    static func scheduleWeekly(weekday: Int, hour: Int, minute: Int) async throws {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [weeklyRequestIdentifier])

        let content = UNMutableNotificationContent()
        content.title = "Time for a quick check-in"
        content.body = "Open Red Flags to update your notes."
        content.sound = .default

        var components = DateComponents()
        components.calendar = .current
        components.timeZone = .current
        components.weekday = weekday
        components.hour = hour
        components.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(
            identifier: weeklyRequestIdentifier,
            content: content,
            trigger: trigger
        )
        try await center.add(request)
    }

    static func cancelWeekly() {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [weeklyRequestIdentifier])
    }
}

enum ReviewRequestCoordinator {
    private static let lastVersionKey = "lastReviewRequestVersion"
    private static let lastDateKey = "lastReviewRequestDate"
    private static let cooldown: TimeInterval = 120 * 24 * 60 * 60

    static func shouldRequest(
        personCount: Int,
        now: Date = Date(),
        defaults: UserDefaults = .standard
    ) -> Bool {
        guard personCount >= 3 else { return false }

        let currentVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "unknown"
        guard defaults.string(forKey: lastVersionKey) != currentVersion else { return false }

        if let lastDate = defaults.object(forKey: lastDateKey) as? Date,
           now.timeIntervalSince(lastDate) < cooldown {
            return false
        }
        return true
    }

    static func markRequested(
        now: Date = Date(),
        defaults: UserDefaults = .standard
    ) {
        let currentVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "unknown"
        defaults.set(currentVersion, forKey: lastVersionKey)
        defaults.set(now, forKey: lastDateKey)
    }
}
