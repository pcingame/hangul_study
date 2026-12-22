import Foundation

struct TranslationRecord: Codable, Identifiable, Equatable {
    var id = UUID()
    var date = Date()
    let korean: String
    /// Rỗng khi chưa dịch được — vẫn giữ lại phần tiếng Hàn đã ghi.
    var translated = ""
}

/// Lịch sử "Ghi âm & dịch", chỉ lưu văn bản trên máy, mới nhất đứng đầu.
@MainActor
final class TranslationHistory: ObservableObject {
    static let shared = TranslationHistory()
    // ponytail: tối đa 50 bản ghi trong UserDefaults; cần nhiều hơn thì chuyển sang file/SwiftData.
    static let limit = 50

    @Published private(set) var records: [TranslationRecord] = []

    private let defaults: UserDefaults
    private let key = "translationHistory"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: key),
           let decoded = try? JSONDecoder().decode([TranslationRecord].self, from: data) {
            records = decoded
        }
    }

    func add(korean: String) -> UUID {
        let record = TranslationRecord(korean: korean)
        records = Array(([record] + records).prefix(Self.limit))
        save()
        return record.id
    }

    func setTranslation(_ text: String, for id: UUID?) {
        guard let index = records.firstIndex(where: { $0.id == id }) else { return }
        records[index].translated = text
        save()
    }

    func delete(at offsets: IndexSet) {
        for index in offsets.sorted(by: >) { records.remove(at: index) }
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(records) { defaults.set(data, forKey: key) }
    }
}
