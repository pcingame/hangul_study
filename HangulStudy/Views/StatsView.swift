import Charts
import SwiftUI

/// Thống kê học tập: chuỗi ngày, số câu mỗi ngày, tỉ lệ đúng và các mục hay sai.
struct StatsView: View {
    let language: AppLanguage

    @ObservedObject private var letters = ProgressStore.shared
    @ObservedObject private var vocab = ProgressStore.vocab
    @AppStorage("learnedVocab") private var learnedRaw = ""

    private var hardest: [(key: String, detail: String, wrong: Int)] {
        let hardLetters = letters.hardestKeys.compactMap { key in
            HangulData.all.first { $0.character == key }.map { (key, $0.romanization, letters.entries[key]?.wrong ?? 0) }
        }
        let hardWords = vocab.hardestKeys.compactMap { key in
            StudyContent.vocabulary.first { $0.word == key }.map { (key, $0.meaning, vocab.entries[key]?.wrong ?? 0) }
        }
        return Array((hardLetters + hardWords).sorted { $0.2 > $1.2 }.prefix(10))
    }

    private var accuracy: String {
        let entries = Array(letters.entries.values) + Array(vocab.entries.values)
        let correct = entries.map(\.correct).reduce(0, +), total = correct + entries.map(\.wrong).reduce(0, +)
        return total == 0 ? "—" : (Double(correct) / Double(total)).formatted(.percent.precision(.fractionLength(0)))
    }

    var body: some View {
        List {
            Section {
                LabeledContent(L.streak(language), value: "\(StudyStreak.current())")
                LabeledContent(L.lettersLearned(language), value: "\(letters.learnedCount) / \(HangulData.all.count)")
                LabeledContent(L.statsWordsLearned(language), value: "\(StudyContent.learnedIDs(learnedRaw).count) / \(StudyContent.vocabulary.count)")
                LabeledContent(L.statsAccuracy(language), value: accuracy)
            }

            Section(L.statsChart(language)) {
                Chart(StudyStreak.recentActivity(days: 14), id: \.day) { item in
                    BarMark(x: .value(L.statsDay(language), item.day, unit: .day), y: .value(L.statsAnswers(language), item.count))
                }
                .foregroundStyle(.tint)
                .frame(height: 180)
                .padding(.vertical, 6)
            }

            Section(L.studyWeak(language)) {
                if hardest.isEmpty { Text(L.statsNoWeak(language)).foregroundStyle(.secondary) }
                ForEach(hardest, id: \.key) { item in
                    Button {
                        SpeechService.shared.speak(HangulData.all.first { $0.character == item.key }?.spoken ?? item.key)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.key)
                                Text(item.detail).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("\(L.statsWrong(language)) \(item.wrong)").font(.footnote.monospacedDigit()).foregroundStyle(.secondary)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .navigationTitle(L.statsTitle(language))
        .navigationBarTitleDisplayMode(.inline)
    }
}
