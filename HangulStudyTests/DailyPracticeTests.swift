import Foundation
import Testing
@testable import HangulStudy

@MainActor
struct DailyPracticeTests {
    private func defaults() -> UserDefaults { UserDefaults(suiteName: "daily-\(UUID().uuidString)")! }
    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private func daysAgo(_ days: Int) -> Date { Calendar.current.date(byAdding: .day, value: -days, to: now)! }

    @Test func streakCountsConsecutiveDaysOnly() {
        #expect(StudyStreak.advanced(count: 0, last: nil, now: now) == 1)
        #expect(StudyStreak.advanced(count: 4, last: now, now: now) == 4)
        #expect(StudyStreak.advanced(count: 4, last: daysAgo(1), now: now) == 5)
        #expect(StudyStreak.advanced(count: 4, last: daysAgo(2), now: now) == 1)
        #expect(StudyStreak.current(count: 4, last: daysAgo(1), now: now) == 4)
        #expect(StudyStreak.current(count: 4, last: daysAgo(2), now: now) == 0)
    }

    @Test func answeringStartsTheStreak() {
        let store = defaults()
        ProgressStore(defaults: store).record(key: "물", correct: true)
        #expect(StudyStreak.current(store) == 1)
    }

    @Test func dailyReviewPutsDueItemsFirstAndFillsWithNewOnes() {
        let letters = ProgressStore(defaults: defaults()), vocab = ProgressStore(defaults: defaults())
        letters.record(key: "ㄱ", correct: false)
        vocab.record(key: "학생", correct: false)
        #expect(DailyReview.dueCount(letters: letters, vocab: vocab) == 2)
        let questions = DailyReview.questions(letters: letters, vocab: vocab)
        #expect(questions.count == 10)
        #expect(Set(questions.map(\.sentence)).count == 10)
        #expect(questions.contains { $0.sentence == "ㄱ" } && questions.contains { $0.sentence == "학생" })
        for question in questions {
            #expect(question.options.contains(question.answer) && Set(question.options).count == 4)
        }
    }

    @Test func dailyReviewMovesOnToWordsOnceLettersAreDone() {
        let letters = ProgressStore(defaults: defaults()), vocab = ProgressStore(defaults: defaults())
        HangulData.all.forEach { letters.record($0, correct: true) }
        #expect(DailyReview.questions(letters: letters, vocab: vocab).map(\.sentence)
                == StudyContent.vocabulary.prefix(10).map(\.word))
    }

    @Test func activityCountsAnswersPerDay() {
        let store = defaults()
        let progress = ProgressStore(defaults: store)
        progress.record(key: "물", correct: true)
        progress.record(key: "물", correct: false)
        let recent = StudyStreak.recentActivity(days: 14, store)
        #expect(recent.count == 14 && recent.last?.count == 2)
        #expect(recent.dropLast().allSatisfy { $0.count == 0 })
    }

    @Test func hardestListsMissedItemsWorstFirst() {
        let progress = ProgressStore(defaults: defaults())
        progress.record(key: "a", correct: true)
        progress.record(key: "b", correct: false)
        for _ in 0..<3 { progress.record(key: "c", correct: false) }
        #expect(progress.hardestKeys == ["c", "b"])
        for _ in 0..<4 { progress.record(key: "c", correct: true) } // đã thuộc thì không còn trong danh sách
        #expect(progress.hardestKeys == ["b"])
    }

    @Test func addToReviewMakesDueWithoutCountingAsWrong() {
        let progress = ProgressStore(defaults: defaults())
        progress.record(key: "물", correct: true)
        progress.addToReview(key: "물")
        progress.addToReview(key: "책")
        #expect(progress.isReviewDue(key: "물") && progress.isReviewDue(key: "책"))
        #expect(progress.entries["물"]?.box == 1 && progress.hardestKeys.isEmpty)
    }

    @Test func sentencePiecesAreShufflableAndUnpunctuated() {
        let usable = SentenceBuilderView.usable(StudyContent.vocabulary)
        #expect(usable.count > 500)
        for word in usable {
            #expect(word.sentencePieces.allSatisfy { !$0.hasSuffix(".") && !$0.hasSuffix("?") })
        }
    }

    @Test func missedOffsetsPointAtWrongSyllables() {
        #expect(PronunciationScorer.missedOffsets(recognized: "저는 학생이에요", expected: "저는 학생이에요.").isEmpty)
        #expect(PronunciationScorer.missedOffsets(recognized: "저는 학교이에요", expected: "저는 학생이에요.") == [4])
        #expect(PronunciationScorer.missedOffsets(recognized: "", expected: "네, 네") == [0, 3])
    }

    @Test func historyPersistsNewestFirstAndCaps() {
        let store = defaults()
        let history = TranslationHistory(defaults: store)
        for i in 0..<55 { _ = history.add(korean: "\(i)") }
        history.setTranslation("bản dịch", for: history.records[0].id)
        let reloaded = TranslationHistory(defaults: store)
        #expect(reloaded.records.count == TranslationHistory.limit)
        #expect(reloaded.records[0].korean == "54" && reloaded.records[0].translated == "bản dịch")
        reloaded.delete(at: [0])
        #expect(reloaded.records[0].korean == "53")
    }
}
