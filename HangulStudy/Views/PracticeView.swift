import SwiftUI

/// Mục "Luyện" của từ vựng: nói theo câu, nghe chép, nghe rảnh tay — đều dùng bộ từ đang lọc.
struct PracticeMenuView: View {
    let language: AppLanguage
    let words: [Vocab]

    /// Câu có chữ số ("3층") bị loại: nghe là "삼 층" nên không so khớp công bằng được.
    private var sentences: [Vocab] {
        words.filter { !$0.example.contains { $0.isNumber || $0 == "—" } }
    }

    var body: some View {
        List {
            NavigationLink { SpeakPracticeView(language: language, words: sentences) } label: {
                row(L.speakTitle, L.speakSubtitle, "waveform.and.mic")
            }
            NavigationLink { DictationView(language: language, words: sentences) } label: {
                row(L.dictationTitle, L.dictationSubtitle, "keyboard")
            }
            NavigationLink { SentenceBuilderView(language: language, words: words) } label: {
                row(L.builderTitle, L.builderSubtitle, "square.stack.3d.down.right")
            }
            NavigationLink { HandsFreeView(language: language, words: words) } label: {
                row(L.handsFreeTitle, L.handsFreeSubtitle, "headphones")
            }
        }
        .listStyle(.plain)
        .disabled(words.isEmpty)
    }

    private func row(_ title: Bilingual, _ subtitle: Bilingual, _ icon: String) -> some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text(title(language))
                Text(subtitle(language)).font(.caption).foregroundStyle(.secondary)
            }
        } icon: { Image(systemName: icon) }
        .padding(.vertical, 6)
    }
}

/// Câu mẫu với các âm tiết sai tô đỏ (kèm gạch chân để không chỉ dựa vào màu).
private struct MarkedSentence: View {
    let expected: String
    let heard: String?

    var body: some View {
        Text(marked).font(.title2)
    }

    private var marked: AttributedString {
        guard let heard else { return AttributedString(expected) }
        let missed = PronunciationScorer.missedOffsets(recognized: heard, expected: expected)
        return expected.enumerated().reduce(into: AttributedString()) { result, item in
            var piece = AttributedString(String(item.element))
            if missed.contains(item.offset) {
                piece.foregroundColor = .red
                piece.underlineStyle = .single
            }
            result += piece
        }
    }
}

struct SpeakPracticeView: View {
    let language: AppLanguage
    let words: [Vocab]

    @ObservedObject private var speech = PronunciationService.shared
    @State private var round: [Vocab] = []
    @State private var index = 0
    @State private var heard: String?
    @State private var scores: [Int: Int] = [:]

    private static let passScore = 80

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                if round.isEmpty {
                    Text(L.studyEmpty(language)).foregroundStyle(.secondary)
                } else if index >= round.count {
                    ResultView(correct: scores.values.filter { $0 >= Self.passScore }.count, total: round.count) {
                        Button(L.tryAgain(language), action: restart).buttonStyle(.borderedProminent)
                    }
                } else {
                    sentence(round[index])
                }
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding()
        }
        .navigationTitle(L.speakTitle(language))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { if round.isEmpty { restart() } }
        .onDisappear { speech.stopRecording() }
    }

    @ViewBuilder
    private func sentence(_ word: Vocab) -> some View {
        Text("\(index + 1)/\(round.count)").font(.caption).foregroundStyle(.secondary)
        ProgressView(value: Double(index), total: Double(round.count))
        MarkedSentence(expected: word.example, heard: heard)
        Text(word.translation).foregroundStyle(.secondary)

        Button { SpeechService.shared.speak(word.example) } label: {
            Label(L.listen(language), systemImage: "speaker.wave.2.fill")
        }
        .buttonStyle(.bordered)
        .disabled(speech.isRecording)

        Button { toggle(word) } label: {
            Label(speech.isRecording ? L.stopRecording(language) : L.recordPronunciation(language),
                  systemImage: speech.isRecording ? "stop.circle.fill" : "mic.circle.fill")
                .font(.title3)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        .tint(speech.isRecording ? .red : .accentColor)

        if speech.isRecording { AudioLevelMeter(level: speech.audioLevel).frame(maxWidth: 240) }

        if speech.authorizationStatus == .denied {
            Text(L.pronunciationPermissionDenied(language)).font(.caption).foregroundStyle(.secondary)
        } else if !speech.isOnDeviceRecognitionAvailable {
            Text(L.pronunciationOnDeviceUnavailable(language)).font(.caption).foregroundStyle(.secondary)
        }

        if let heard {
            if let score = scores[index] {
                Text("\(score)%").font(.title.bold().monospacedDigit())
                    .foregroundStyle(score >= Self.passScore ? .green : .orange)
                Text("\(L.machineHeard(language)): \(heard)")
                Text(L.speakScoreNote(language)).font(.caption).foregroundStyle(.secondary)
            } else {
                Text(L.pronunciationEmpty(language)).foregroundStyle(.secondary)
            }
        }

        Button(index + 1 == round.count ? L.seeResult(language) : L.nextQuestion(language)) {
            speech.stopRecording()
            heard = nil
            index += 1
        }
        .buttonStyle(.bordered)
    }

    private func toggle(_ word: Vocab) {
        if speech.isRecording { return speech.finishRecording() }
        SpeechService.shared.stop()
        heard = nil
        Task {
            guard await speech.requestAuthorization() else { return }
            speech.startRecording(maxDuration: 15) { text in
                heard = text
                scores[index] = PronunciationScorer.score(recognized: text, expected: word.example)
                if !text.isEmpty { StudyStreak.recordToday() }
            }
        }
    }

    private func restart() {
        round = Array(words.shuffled().prefix(10))
        index = 0
        heard = nil
        scores = [:]
    }
}

struct DictationView: View {
    let language: AppLanguage
    let words: [Vocab]

    @State private var round: [Vocab] = []
    @State private var index = 0
    @State private var wholeSentence = false
    @State private var typed = ""
    /// Đáp án đã nộp của câu hiện tại.
    @State private var submitted: String?
    @State private var correctCount = 0
    @FocusState private var focused: Bool

    private func target(_ word: Vocab) -> String { wholeSentence ? word.example : word.word }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                Picker("", selection: $wholeSentence) {
                    Text(L.dictationWord(language)).tag(false)
                    Text(L.dictationSentence(language)).tag(true)
                }
                .pickerStyle(.segmented)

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
        .navigationTitle(L.dictationTitle(language))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { if round.isEmpty { restart() } }
        .onChange(of: wholeSentence) { restart() }
        .onDisappear { SpeechService.shared.stop() }
    }

    @ViewBuilder
    private func question(_ word: Vocab) -> some View {
        Text("\(index + 1)/\(round.count)").font(.caption).foregroundStyle(.secondary)
        ProgressView(value: Double(index), total: Double(round.count))

        Button { SpeechService.shared.speak(target(word)) } label: {
            Label(L.listen(language), systemImage: "speaker.wave.3.fill").font(.title3)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)

        TextField(L.dictationPlaceholder(language), text: $typed)
            .textFieldStyle(.roundedBorder)
            .font(.title3)
            .autocorrectionDisabled()
            .focused($focused)
            .disabled(submitted != nil)
            .onSubmit { submit(word) }

        if let submitted {
            let correct = PronunciationScorer.score(recognized: submitted, expected: target(word)) == 100
            Image(systemName: correct ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.largeTitle).foregroundStyle(correct ? .green : .red)
                .accessibilityLabel(correct ? L.correctAnswer(language) : L.wrongAnswer(language))
            MarkedSentence(expected: target(word), heard: submitted)
            Text(wholeSentence ? word.translation : word.meaning).foregroundStyle(.secondary)
            Button(index + 1 == round.count ? L.seeResult(language) : L.nextQuestion(language)) { next() }
                .buttonStyle(.borderedProminent)
        } else {
            Button(L.checkAnswer(language)) { submit(word) }
                .buttonStyle(.bordered)
                .disabled(typed.trimmingCharacters(in: .whitespaces).isEmpty)
            Text(L.dictationKeyboardHint(language)).font(.caption).foregroundStyle(.secondary)
        }
    }

    private func submit(_ word: Vocab) {
        guard submitted == nil, !typed.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        submitted = typed
        focused = false
        let correct = PronunciationScorer.score(recognized: typed, expected: target(word)) == 100
        if correct { correctCount += 1 }
        if wholeSentence {
            StudyStreak.recordToday()
        } else {
            ProgressStore.vocab.record(key: word.word, correct: correct)
        }
        if correct { SoundEffects.shared.playCorrect() } else { SoundEffects.shared.playWrong() }
    }

    private func next() {
        index += 1
        typed = ""
        submitted = nil
        if index < round.count {
            focused = true
            SpeechService.shared.speak(target(round[index]))
        }
    }

    private func restart() {
        round = Array(words.shuffled().prefix(10))
        index = 0
        typed = ""
        submitted = nil
        correctCount = 0
    }
}

struct HandsFreeView: View {
    let language: AppLanguage
    @StateObject private var player: HandsFreePlayer

    init(language: AppLanguage, words: [Vocab]) {
        self.language = language
        _player = StateObject(wrappedValue: HandsFreePlayer(words: words))
    }

    var body: some View {
        VStack(spacing: 20) {
            if player.words.isEmpty {
                Text(L.studyEmpty(language)).foregroundStyle(.secondary)
            } else {
                let word = player.words[player.index]
                Text("\(player.index + 1)/\(player.words.count)").font(.caption).foregroundStyle(.secondary)
                Spacer()
                Text(word.word).font(.largeTitle.weight(.semibold))
                Text(word.meaning).font(.title3)
                Text(word.example)
                Text(word.translation).font(.callout).foregroundStyle(.secondary)
                Spacer()
                HStack(spacing: 44) {
                    control("backward.fill", L.previousWord) { player.skip(-1) }
                    control(player.isPlaying ? "pause.circle.fill" : "play.circle.fill",
                            player.isPlaying ? L.pausePlayback : L.startPlayback, size: 64) { player.toggle() }
                    control("forward.fill", L.nextWord) { player.skip(1) }
                }
                Text(L.handsFreeHint(language)).font(.caption).foregroundStyle(.secondary)
            }
        }
        .multilineTextAlignment(.center)
        .padding()
        .navigationTitle(L.handsFreeTitle(language))
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear { player.stop() }
    }

    private func control(_ icon: String, _ label: Bilingual, size: CGFloat = 28, action: @escaping () -> Void) -> some View {
        Button(action: action) { Image(systemName: icon).font(.system(size: size)) }
            .accessibilityLabel(label(language))
    }
}
