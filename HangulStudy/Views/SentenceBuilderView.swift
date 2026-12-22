import SwiftUI

/// Xếp câu: các từ của câu ví dụ bị xáo trộn, chạm để xếp lại cho khớp nghĩa tiếng Việt.
struct SentenceBuilderView: View {
    let language: AppLanguage
    let words: [Vocab]

    @State private var round: [Vocab] = []
    @State private var index = 0
    /// Các mảnh đã xáo; dùng vị trí làm định danh vì một câu có thể lặp từ.
    @State private var pieces: [String] = []
    @State private var chosen: [Int] = []
    @State private var checked = false
    @State private var correctCount = 0

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                if round.isEmpty {
                    Text(L.studyEmpty(language)).foregroundStyle(.secondary)
                } else if index >= round.count {
                    ResultView(correct: correctCount, total: round.count) {
                        Button(L.tryAgain(language), action: restart).buttonStyle(.borderedProminent)
                    }
                } else {
                    question(round[index])
                }
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding()
        }
        .navigationTitle(L.builderTitle(language))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { if round.isEmpty { restart() } }
        .onDisappear { SpeechService.shared.stop() }
    }

    @ViewBuilder
    private func question(_ word: Vocab) -> some View {
        Text("\(index + 1)/\(round.count)").font(.caption).foregroundStyle(.secondary)
        ProgressView(value: Double(index), total: Double(round.count))
        Text(word.translation).font(.title3)

        FlowLayout {
            ForEach(chosen, id: \.self) { piece in
                chip(pieces[piece]) { chosen.removeAll { $0 == piece } }
            }
        }
        .frame(maxWidth: .infinity, minHeight: 56)
        .padding(10)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))

        if checked {
            let correct = isCorrect(word)
            Label(correct ? L.correctAnswer(language) : L.builderDifferent(language),
                  systemImage: correct ? "checkmark.circle.fill" : "arrow.triangle.2.circlepath")
                .foregroundStyle(correct ? .green : .orange)
            Text(word.example).font(.title2)
            if !correct { Text(L.builderOrderNote(language)).font(.caption).foregroundStyle(.secondary) }
            Button { SpeechService.shared.speak(word.example) } label: { Label(L.listen(language), systemImage: "speaker.wave.2.fill") }
                .buttonStyle(.bordered)
            Button(index + 1 == round.count ? L.seeResult(language) : L.nextQuestion(language)) { show(index + 1) }
                .buttonStyle(.borderedProminent)
        } else {
            FlowLayout {
                ForEach(pieces.indices.filter { !chosen.contains($0) }, id: \.self) { piece in
                    chip(pieces[piece]) { chosen.append(piece) }
                }
            }
            .frame(maxWidth: .infinity)
            Button(L.checkAnswer(language)) { check(word) }
                .buttonStyle(.borderedProminent)
                .disabled(chosen.count < pieces.count)
        }
    }

    private func chip(_ text: String, action: @escaping () -> Void) -> some View {
        Button(text, action: action).buttonStyle(.bordered).font(.title3).disabled(checked)
    }

    private func isCorrect(_ word: Vocab) -> Bool { chosen.map { pieces[$0] } == word.sentencePieces }

    private func check(_ word: Vocab) {
        checked = true
        StudyStreak.recordToday()
        if isCorrect(word) {
            correctCount += 1
            SoundEffects.shared.playCorrect()
        } else {
            SoundEffects.shared.playWrong()
        }
    }

    private func show(_ next: Int) {
        index = next
        chosen = []
        checked = false
        guard round.indices.contains(next) else { return }
        let ordered = round[next].sentencePieces
        repeat { pieces = ordered.shuffled() } while pieces == ordered // `usable` bảo đảm có thứ tự khác
    }

    private func restart() {
        round = Array(Self.usable(words).shuffled().prefix(10))
        correctCount = 0
        show(0)
    }

    /// Câu từ 3 mảnh trở lên; ngắn hơn thì gần như không phải xếp.
    static func usable(_ words: [Vocab]) -> [Vocab] {
        words.filter { $0.sentencePieces.count >= 3 && Set($0.sentencePieces).count > 1 }
    }
}

extension Vocab {
    /// Các từ của câu ví dụ, bỏ dấu câu để dấu chấm không làm lộ từ cuối.
    var sentencePieces: [String] {
        example.split(separator: " ").map { $0.trimmingCharacters(in: .punctuationCharacters) }.filter { !$0.isEmpty }
    }
}

/// Xếp các mảnh thành hàng, căn giữa, hết chỗ thì xuống dòng.
private struct FlowLayout: Layout {
    private let spacing: CGFloat = 8

    private func rows(_ subviews: Subviews, width: CGFloat) -> [[(index: Int, size: CGSize)]] {
        var rows: [[(index: Int, size: CGSize)]] = [[]], used: CGFloat = 0
        for index in subviews.indices {
            let size = subviews[index].sizeThatFits(ProposedViewSize(width: width, height: nil))
            if !rows[rows.count - 1].isEmpty, used + size.width > width {
                rows.append([])
                used = 0
            }
            rows[rows.count - 1].append((index, size))
            used += size.width + spacing
        }
        return rows.filter { !$0.isEmpty }
    }

    private func height(_ row: [(index: Int, size: CGSize)]) -> CGFloat { row.map(\.size.height).max() ?? 0 }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.replacingUnspecifiedDimensions(by: CGSize(width: 320, height: 0)).width
        let rows = rows(subviews, width: width)
        return CGSize(width: width, height: rows.map(height).reduce(0, +) + spacing * CGFloat(max(rows.count - 1, 0)))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in rows(subviews, width: bounds.width) {
            let rowWidth = row.map(\.size.width).reduce(0, +) + spacing * CGFloat(row.count - 1)
            var x = bounds.minX + (bounds.width - rowWidth) / 2
            for item in row {
                subviews[item.index].place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(item.size))
                x += item.size.width + spacing
            }
            y += height(row) + spacing
        }
    }
}
