import Testing
import UIKit
@testable import HangulStudy

struct KoreanLookupTests {
    private func words(_ text: String) -> [String] { KoreanLookup.lookup(text).words.map(\.word) }
    private func grammar(_ text: String) -> [Int] { KoreanLookup.lookup(text).grammar.map(\.id) }

    @Test func findsConjugatedAndIrregularVerbs() {
        #expect(words("몰라요. 어제 너무 바빠서 못 들었어요.") == ["모르다", "어제", "너무", "바쁘다", "듣다"])
        #expect(words("갈게요") == ["가다"])
        #expect(words("더우니까").contains("덥다"))
        #expect(words("한국에 사는").contains("살다"))
    }

    @Test func doesNotSplitUnrelatedWords() {
        #expect(words("가게에서 가방을") == ["가게", "가방"]) // không lẫn 가다
        #expect(words("간호사").isEmpty)
        #expect(words("Hello 123").isEmpty)
    }

    @Test func singleSyllableDigitsNeedANumberNearby() {
        #expect(words("이 사진은") == ["사진"])
        #expect(!words("일이 많아서").contains("일"))
        #expect(words("이 층에").contains("이"))
        #expect(words("오 월").contains("오"))
    }

    @Test func conjunctionsAreNotMistakenForGrammar() {
        #expect(!grammar("그래서 우리는").contains(32) && !grammar("혼자서 먹어요").contains(32))
        #expect(!grammar("가려고 해요").contains(16))
        #expect(grammar("바빠서 못 가요").contains(32) && grammar("먹고 가요").contains(16))
    }

    @Test func prefersPhrases() {
        #expect(words("목이 아파요") == ["목이 아프다"])
    }

    /// Mỗi câu ví dụ phải tra ra được từ của nó; một số ít bị nuốt vào cụm dài hơn (사진 trong 사진을 찍다).
    @Test func findsAlmostEveryWordInItsOwnExample() {
        let missed = StudyContent.vocabulary.filter { word in !KoreanLookup.lookup(word.example).words.contains { $0.id == word.id } }
        #expect(missed.count <= 25)
    }

    @Test func grammarPatternsMatchTheirOwnExamples() {
        let ids = Set(StudyContent.grammar.map(\.id))
        for id in KoreanLookup.grammarPatterns.keys { #expect(ids.contains(id)) }
        for point in StudyContent.grammar where KoreanLookup.grammarPatterns[point.id] != nil {
            #expect(point.examples.contains { grammar($0.korean).contains(point.id) }, "\(point.title)")
        }
        #expect(grammar("저는 학교에서 공부해요").contains(7))
    }

    @Test @MainActor func readsKoreanLinesFromAnImage() async {
        let image = UIGraphicsImageRenderer(size: CGSize(width: 1000, height: 400)).image { context in
            UIColor.white.setFill(); context.fill(CGRect(x: 0, y: 0, width: 1000, height: 400))
            for (i, line) in ["저는 학교에서 공부해요.", "Bài tập 1", "어제 영화를 봤어요."].enumerated() {
                (line as NSString).draw(at: CGPoint(x: 40, y: 30 + 120 * i), withAttributes: [.font: UIFont.systemFont(ofSize: 56)])
            }
        }
        let lines = await TextScanner.koreanLines(in: image.cgImage!)
        #expect(lines == ["저는 학교에서 공부해요.", "어제 영화를 봤어요."])
    }
}
