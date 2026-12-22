import SwiftUI
import Translation

/// Ghi âm giọng nói tiếng Hàn, nhận diện trên máy rồi dịch ngay sang ngôn ngữ của app (Việt/Anh)
/// bằng framework Translation của Apple (iOS 18+, dịch trên máy, tự hỏi tải gói ngôn ngữ lần đầu).
@available(iOS 18.0, *)
struct SpeechTranslateView: View {
    let language: AppLanguage

    @StateObject private var speech = PronunciationService.shared
    @State private var korean = ""
    @State private var translated = ""
    @State private var failed = false
    @State private var recordID: UUID?
    @State private var config: TranslationSession.Configuration?

    var body: some View {
        VStack(spacing: 20) {
            if !speech.isOnDeviceRecognitionAvailable && speech.longFormFormat == nil {
                Text(L.pronunciationOnDeviceUnavailable(language)).foregroundStyle(.secondary)
            } else if speech.authorizationStatus == .denied {
                Text(L.pronunciationPermissionDenied(language)).foregroundStyle(.secondary)
            }

            if speech.isRecording {
                AudioLevelMeter(level: speech.audioLevel)
            }

            // Chạm để bắt đầu, chạm lần nữa để dừng & dịch — ghi đoạn dài không phải giữ tay.
            Button {
                if speech.isRecording { speech.finishRecording() } else { start() }
            } label: {
                Label(speech.isRecording ? L.stopToTranslate(language) : L.tapToRecord(language),
                      systemImage: speech.isRecording ? "stop.circle.fill" : "mic.circle.fill")
                    .font(.title3)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(speech.isRecording ? Color.red : Color.accentColor, in: Capsule())
                    .foregroundStyle(.white)
            }

            // Đang ghi thì hiện chữ nhận diện trực tiếp; đoạn dài thì cuộn được.
            let shown = speech.isRecording || korean.isEmpty ? speech.recognizedText : korean
            if !shown.isEmpty {
                ScrollView {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(L.youSaid(language)).font(.caption).foregroundStyle(.secondary)
                        Text(shown).font(.title3)
                        if !translated.isEmpty {
                            Divider()
                            Text(L.translation(language)).font(.caption).foregroundStyle(.secondary)
                            Text(translated).font(.title3)
                        } else if failed {
                            Text(L.translationFailed(language)).foregroundStyle(.secondary)
                        }
                    }
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            Spacer(minLength: 0)
        }
        .padding()
        .navigationTitle(L.speechTranslateTitle(language))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            NavigationLink { TranslationHistoryView(language: language) } label: { Image(systemName: "clock.arrow.circlepath") }
                .accessibilityLabel(L.historyTitle(language))
        }
        .translationTask(config) { session in
            do {
                translated = try await session.translate(korean).targetText
                TranslationHistory.shared.setTranslation(translated, for: recordID)
            } catch {
                failed = true
            }
        }
        .task { await speech.prepareLongForm() }
        // Màn hình tự khoá giữa chừng sẽ làm ngắt ghi âm.
        .onChange(of: speech.isRecording) { _, recording in
            UIApplication.shared.isIdleTimerDisabled = recording
        }
        .onDisappear {
            speech.stopRecording()
            UIApplication.shared.isIdleTimerDisabled = false
        }
    }

    private func start() {
        Task {
            guard await speech.requestAuthorization() else { return }
            korean = ""; translated = ""; failed = false
            speech.startRecording(maxDuration: 300, stopOnSilence: false, onFinish: finish)
        }
    }

    private func finish(_ text: String) {
        korean = text
        guard !text.isEmpty else { return }
        recordID = TranslationHistory.shared.add(korean: text)
        failed = false
        if config == nil {
            config = .init(source: .init(identifier: "ko"),
                           target: .init(identifier: language == .vi ? "vi" : "en"))
        } else {
            config?.invalidate()
        }
    }
}
