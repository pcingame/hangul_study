import SwiftUI

struct LearnView: View {
    let language: AppLanguage

    @State private var selectedLetter: HangulLetter?
    @State private var showRemainingOnly = false
    @State private var showSettings = false
    @ObservedObject private var progress = ProgressStore.shared
    @ObservedObject private var vocab = ProgressStore.vocab
    // Theo dõi để thẻ "hôm nay" cập nhật ngay khi chuỗi ngày đổi.
    @AppStorage(StudyStreak.countKey) private var streakCount = 0

    private let columns = [GridItem(.adaptive(minimum: 76), spacing: 12)]

    private func letters(in category: HangulCategory) -> [HangulLetter] {
        HangulData.letters(in: category).filter {
            !showRemainingOnly || !progress.entry(for: $0).isLearned
        }
    }

    private var hasVisibleLetters: Bool {
        HangulCategory.allCases.contains { !letters(in: $0).isEmpty }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    todayCard
                    progressHeader

                    Picker(L.learnFilterAll(language), selection: $showRemainingOnly) {
                        Text(L.learnFilterAll(language)).tag(false)
                        Text(L.learnFilterRemaining(language)).tag(true)
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    .padding(.horizontal)

                    if hasVisibleLetters {
                        ForEach(HangulCategory.allCases) { category in
                            let items = letters(in: category)
                            if !items.isEmpty {
                                VStack(alignment: .leading, spacing: 10) {
                                    Text(category.title(language))
                                        .font(.headline)
                                        .padding(.horizontal)

                                    LazyVGrid(columns: columns, spacing: 12) {
                                        ForEach(items) { letter in
                                            Button {
                                                selectedLetter = letter
                                            } label: {
                                                LetterTile(letter: letter,
                                                           isLearned: progress.entry(for: letter).isLearned)
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                    .padding(.horizontal)
                                }
                            }
                        }
                    } else {
                        ContentUnavailableView(L.learnAllLearned(language),
                                               systemImage: "checkmark.seal.fill")
                            .padding(.top, 40)
                    }
                }
                .padding(.vertical)
                .animation(.default, value: showRemainingOnly)
            }
            .navigationTitle(L.learnTitle(language))
            .sheet(item: $selectedLetter) { letter in
                LetterDetailView(letter: letter, language: language)
            }
            .toolbar {
                if #available(iOS 18.0, *) {
                    ToolbarItem(placement: .topBarTrailing) {
                        NavigationLink { SpeechTranslateView(language: language) } label: { Image(systemName: "mic") }
                            .accessibilityLabel(L.speechTranslateTitle(language))
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showSettings = true } label: { Image(systemName: "gearshape") }
                        .accessibilityLabel(L.settingsTab(language))
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView().presentationDragIndicator(.visible)
            }
        }
    }

    private var todayCard: some View {
        let due = DailyReview.dueCount(letters: progress, vocab: vocab)
        let streak = streakCount > 0 ? StudyStreak.current() : 0
        return NavigationLink {
            GrammarExerciseView(language: language, reloadKey: "today",
                                makeQuestions: { DailyReview.questions() },
                                onAnswer: { DailyReview.record($0, correct: $1) })
                .navigationTitle(L.todayTitle(language))
                .navigationBarTitleDisplayMode(.inline)
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(L.todayTitle(language)).font(.headline)
                    Text(due > 0 ? "\(due) \(L.todayDue(language))" : L.todayNew(language))
                        .font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer()
                if streak > 0 {
                    Label("\(streak)", systemImage: "flame.fill")
                        .font(.headline.monospacedDigit()).foregroundStyle(.orange)
                        .accessibilityLabel("\(L.streak(language)): \(streak)")
                }
                Image(systemName: "chevron.right").foregroundStyle(.secondary).accessibilityHidden(true)
            }
            .padding()
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
        .padding(.horizontal)
    }

    private var progressHeader: some View {
        let total = HangulData.all.count
        let learned = progress.learnedCount
        return NavigationLink { StatsView(language: language) } label: { VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(L.lettersLearned(language))
                    .font(.subheadline.weight(.medium))
                Spacer()
                Text("\(learned) / \(total)")
                    .font(.subheadline)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                Image(systemName: "chart.bar.xaxis").foregroundStyle(.tint).accessibilityLabel(L.statsTitle(language))
            }
            ProgressView(value: Double(learned), total: Double(max(total, 1)))
        } }
        .buttonStyle(.plain)
        .padding(.horizontal)
    }
}

private struct LetterTile: View {
    let letter: HangulLetter
    let isLearned: Bool

    var body: some View {
        VStack(spacing: 4) {
            Text(letter.character)
                .font(.system(size: 34, weight: .medium))
            Text(letter.romanization)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 76)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
        .overlay(alignment: .topTrailing) {
            if isLearned {
                Image(systemName: "checkmark.seal.fill")
                    .font(.caption2)
                    .foregroundStyle(.tint)
                    .padding(5)
            }
        }
    }
}

#Preview {
    LearnView(language: .vi)
}
