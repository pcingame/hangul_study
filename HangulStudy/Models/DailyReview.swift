import Foundation

/// Chuỗi ngày học liên tiếp, lưu trong UserDefaults.
enum StudyStreak {
    static let countKey = "streakCount"
    static let lastDayKey = "streakLastDay"

    /// Chuỗi mới sau khi học vào `now`.
    static func advanced(count: Int, last: Date?, now: Date = Date(), calendar: Calendar = .current) -> Int {
        guard let last else { return 1 }
        if calendar.isDate(last, inSameDayAs: now) { return max(count, 1) }
        return current(count: count, last: last, now: now, calendar: calendar) + 1
    }

    /// Chuỗi còn hiệu lực để hiển thị: hôm nay chưa học vẫn giữ, bỏ trọn một ngày thì về 0.
    static func current(count: Int, last: Date?, now: Date = Date(), calendar: Calendar = .current) -> Int {
        guard let last, let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: last),
                                                           to: calendar.startOfDay(for: now)).day else { return 0 }
        return days <= 1 ? count : 0
    }

    static func recordToday(_ defaults: UserDefaults = .standard) {
        let last = defaults.object(forKey: lastDayKey) as? Date
        defaults.set(advanced(count: defaults.integer(forKey: countKey), last: last), forKey: countKey)
        defaults.set(Date(), forKey: lastDayKey)
        logActivity(defaults)
    }

    // MARK: Số câu đã làm mỗi ngày

    private static let activityKey = "dailyActivity"
    private static let keptDays = 60

    /// Khóa là số ngày tính từ mốc tham chiếu theo lịch của máy, để bỏ ngày cũ chỉ cần so số.
    private static func dayNumber(_ date: Date, _ calendar: Calendar = .current) -> Int {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: Date(timeIntervalSinceReferenceDate: 0)),
                                to: calendar.startOfDay(for: date)).day ?? 0
    }

    private static func logActivity(_ defaults: UserDefaults) {
        let today = dayNumber(Date())
        var log = defaults.dictionary(forKey: activityKey) as? [String: Int] ?? [:]
        log["\(today)", default: 0] += 1
        defaults.set(log.filter { (Int($0.key) ?? 0) > today - keptDays }, forKey: activityKey)
    }

    /// Số câu của `days` ngày gần nhất, cũ trước, ngày không học là 0.
    static func recentActivity(days: Int, _ defaults: UserDefaults = .standard) -> [(day: Date, count: Int)] {
        let log = defaults.dictionary(forKey: activityKey) as? [String: Int] ?? [:]
        let today = Calendar.current.startOfDay(for: Date())
        return (0..<days).reversed().compactMap { offset in
            Calendar.current.date(byAdding: .day, value: -offset, to: today).map { ($0, log["\(dayNumber($0))"] ?? 0) }
        }
    }

    static func current(_ defaults: UserDefaults = .standard) -> Int {
        current(count: defaults.integer(forKey: countKey), last: defaults.object(forKey: lastDayKey) as? Date)
    }
}

/// "Ôn tập hôm nay": gộp chữ cái và từ vựng tới hạn; chưa đủ một lượt thì thêm mục mới chưa học.
@MainActor
enum DailyReview {
    static let roundSize = 10

    static func dueCount(letters: ProgressStore = .shared, vocab: ProgressStore = .vocab) -> Int {
        dueLetters(letters).count + dueWords(vocab).count
    }

    static func questions(letters: ProgressStore = .shared, vocab: ProgressStore = .vocab) -> [GrammarExercise] {
        let due = dueLetters(letters).map(question) + StudyContent.vocabQuiz(from: dueWords(vocab))
        if due.count >= roundSize { return Array(due.shuffled().prefix(roundSize)) }

        // Mục mới: hết chữ cái rồi mới tới từ vựng, theo thứ tự giáo trình.
        let missing = roundSize - due.count
        let newLetters = HangulData.all.filter { letters.entries[$0.character] == nil }.prefix(missing)
        let newWords = StudyContent.vocabulary.lazy.filter { vocab.entries[$0.word] == nil }.prefix(missing - newLetters.count)
        return due + newLetters.map(question) + StudyContent.vocabQuiz(from: Array(newWords))
    }

    static func record(_ question: GrammarExercise, correct: Bool) {
        let isLetter = HangulData.all.contains { $0.character == question.sentence }
        (isLetter ? ProgressStore.shared : .vocab).record(key: question.sentence, correct: correct)
    }

    private static func dueLetters(_ store: ProgressStore) -> [HangulLetter] {
        HangulData.all.filter { store.isReviewDue(key: $0.character) }
    }

    private static func dueWords(_ store: ProgressStore) -> [Vocab] {
        StudyContent.vocabulary.filter { store.isReviewDue(key: $0.word) }
    }

    private static func question(_ letter: HangulLetter) -> GrammarExercise {
        let others = Set(HangulData.all.map(\.romanization)).subtracting([letter.romanization])
        return GrammarExercise(sentence: letter.character, vi: "", options: (others.shuffled().prefix(3) + [letter.romanization]).shuffled(),
                               answer: letter.romanization, note: letter.name, unit: nil)
    }
}
