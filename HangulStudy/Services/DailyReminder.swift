import UserNotifications

/// Thông báo cục bộ nhắc học mỗi ngày.
enum DailyReminder {
    private static let id = "dailyReminder"

    /// - Parameter minutes: giờ nhắc, tính bằng phút từ nửa đêm.
    /// - Returns: false nếu người dùng không cho phép thông báo.
    static func schedule(minutes: Int, language: AppLanguage) async -> Bool {
        let center = UNUserNotificationCenter.current()
        guard (try? await center.requestAuthorization(options: [.alert, .sound])) == true else { return false }
        let content = UNMutableNotificationContent()
        content.title = L.todayTitle(language)
        content.body = L.reminderBody(language)
        content.sound = .default
        // ponytail: lặp cố định mỗi ngày, kể cả hôm đã học; muốn bỏ qua thì phải đặt lịch từng ngày.
        let trigger = UNCalendarNotificationTrigger(dateMatching: DateComponents(hour: minutes / 60, minute: minutes % 60), repeats: true)
        // Cùng id nên lịch cũ được thay thế.
        do { try await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger)) } catch { return false }
        return true
    }

    static func cancel() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
    }
}
