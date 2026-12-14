import Foundation
import UserNotifications
import UIKit

final class ReminderManager {
    static let shared = ReminderManager()
    private let center = UNUserNotificationCenter.current()

    private var identifiers: [String] { (1...7).map { "tieguan.reminder.\($0)" } }

    func requestAuthorization(_ completion: @escaping (Bool) -> Void) {
        center.requestAuthorization(options: [.alert, .sound, .badge]) { ok, _ in
            DispatchQueue.main.async { completion(ok) }
        }
    }

    func authorizationStatus(_ completion: @escaping (UNAuthorizationStatus) -> Void) {
        center.getNotificationSettings { settings in
            DispatchQueue.main.async { completion(settings.authorizationStatus) }
        }
    }

    func reschedule(_ s: AppSettings) {
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
        guard s.reminderEnabled, !s.weekdays.isEmpty else { return }

        for weekday in s.weekdays {
            var comps = DateComponents()
            comps.weekday = weekday
            comps.hour = s.hour
            comps.minute = s.minute

            let content = UNMutableNotificationContent()
            content.title = "该去铁馆了 🏋️"
            content.body = "今天还有训练没记吧？点开记一笔，连胜不要断。"
            content.sound = .default

            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
            let request = UNNotificationRequest(identifier: "tieguan.reminder.\(weekday)",
                                                content: content, trigger: trigger)
            center.add(request, withCompletionHandler: nil)
        }
    }

    func cancelAll() {
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }

    /// 前台也能弹提示
    func setupForegroundPresentation() {
        center.delegate = NotificationPresenter.shared
    }
}

final class NotificationPresenter: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationPresenter()

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound])
    }
}
