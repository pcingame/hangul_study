import SwiftUI
import WidgetKit

/// Widget "Từ vựng mỗi ngày": mỗi ngày một từ, lần lượt theo danh sách từ vựng của app.
@main
struct DailyWordWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "DailyWord", provider: DailyWordProvider()) { entry in
            DailyWordView(word: entry.word).containerBackground(.background, for: .widget)
        }
        .configurationDisplayName("Từ vựng mỗi ngày")
        .description("Mỗi ngày một từ tiếng Hàn kèm nghĩa.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
    }
}

struct DailyWordEntry: TimelineEntry {
    let date: Date
    let word: Vocab?
}

struct DailyWordProvider: TimelineProvider {
    private func entry(for date: Date) -> DailyWordEntry {
        let words = StudyContent.vocabulary
        let day = Calendar.current.dateComponents([.day], from: Date(timeIntervalSinceReferenceDate: 0), to: date).day ?? 0
        return DailyWordEntry(date: date, word: words.isEmpty ? nil : words[abs(day) % words.count])
    }

    func placeholder(in context: Context) -> DailyWordEntry { entry(for: Date()) }

    func getSnapshot(in context: Context, completion: @escaping (DailyWordEntry) -> Void) { completion(entry(for: Date())) }

    func getTimeline(in context: Context, completion: @escaping (Timeline<DailyWordEntry>) -> Void) {
        let today = Calendar.current.startOfDay(for: Date())
        let days = (0..<7).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: today) }
        completion(Timeline(entries: days.map(entry), policy: .atEnd))
    }
}

struct DailyWordView: View {
    let word: Vocab?
    @Environment(\.widgetFamily) private var family

    var body: some View {
        if let word {
            VStack(alignment: .leading, spacing: 4) {
                Text(word.word).font(family == .accessoryRectangular ? .headline : .title2.bold())
                if family != .accessoryRectangular {
                    Text(word.reading).font(.caption).foregroundStyle(.secondary)
                }
                Text(word.meaning).font(family == .accessoryRectangular ? .caption : .subheadline)
                if family == .systemMedium {
                    Spacer(minLength: 4)
                    Text(word.example).font(.footnote)
                    Text(word.translation).font(.caption).foregroundStyle(.secondary)
                }
            }
            .minimumScaleFactor(0.6)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
    }
}
