import AVFoundation
import Speech

/// Cần protocol vì `PronunciationService` (iOS 17+) không thể khai báo thuộc tính lưu trữ kiểu iOS 26.
protocol LongFormSession: AnyObject {
    func append(_ buffer: AVAudioPCMBuffer)
    func finish()
    func cancel()
}

/// Nhận diện đoạn nói dài bằng SpeechAnalyzer (iOS 26+), hoàn toàn trên máy. Khác với
/// `SFSpeechRecognizer`, nó chạy liên tục qua các khoảng lặng nên không phải tự ghép/mở lại lượt.
@available(iOS 26.0, macOS 26.0, *)
final class LongFormTranscriber: LongFormSession {
    private static let korean = Locale(identifier: "ko-KR")

    private let analyzer: SpeechAnalyzer
    private let input: AsyncStream<AnalyzerInput>.Continuation
    private let analyzerFormat: AVAudioFormat
    private var converter: AVAudioConverter? // chỉ dùng trên luồng âm thanh
    private var resultsTask: Task<Void, Never>?

    /// Tải gói tiếng Hàn nếu chưa có. Trả về định dạng âm thanh cần dùng, hoặc nil nếu máy không hỗ trợ.
    static func prepare() async -> AVAudioFormat? {
        guard SpeechTranscriber.isAvailable,
              let locale = await SpeechTranscriber.supportedLocale(equivalentTo: korean) else { return nil }
        let transcriber = SpeechTranscriber(locale: locale, preset: .progressiveTranscription)
        do {
            try await AssetInventory.assetInstallationRequest(supporting: [transcriber])?.downloadAndInstall()
        } catch {
            return nil
        }
        return await SpeechAnalyzer.bestAvailableAudioFormat(compatibleWith: [transcriber])
    }

    /// - Parameters:
    ///   - onText: toàn bộ văn bản đến lúc này (phần đã chốt + phần tạm thời).
    ///   - onEnd: đã xử lý hết âm thanh sau `finish()`, hoặc gặp lỗi giữa chừng.
    init(analyzerFormat: AVAudioFormat, onText: @escaping @MainActor (String) -> Void, onEnd: @escaping @MainActor () -> Void) {
        self.analyzerFormat = analyzerFormat
        let transcriber = SpeechTranscriber(locale: Self.korean, preset: .progressiveTranscription)
        let analyzer = SpeechAnalyzer(modules: [transcriber])
        self.analyzer = analyzer
        // Âm thanh xếp hàng trong stream lúc analyzer còn khởi động nên không mất phần đầu.
        let (stream, input) = AsyncStream.makeStream(of: AnalyzerInput.self)
        self.input = input

        resultsTask = Task { @MainActor in
            do {
                try await analyzer.start(inputSequence: stream)
                var finalized = ""
                for try await result in transcriber.results {
                    if Task.isCancelled { return }
                    let text = String(result.text.characters)
                    if result.isFinal { finalized += text }
                    onText((result.isFinal ? finalized : finalized + text).trimmingCharacters(in: .whitespacesAndNewlines))
                }
            } catch {}
            if !Task.isCancelled { onEnd() }
        }
    }

    /// Gọi từ luồng âm thanh. Định dạng mic có thể đổi giữa chừng (cắm/rút tai nghe).
    func append(_ buffer: AVAudioPCMBuffer) {
        if converter?.inputFormat != buffer.format {
            converter = AVAudioConverter(from: buffer.format, to: analyzerFormat)
            converter?.primeMethod = .none
        }
        let ratio = analyzerFormat.sampleRate / buffer.format.sampleRate
        let capacity = AVAudioFrameCount((Double(buffer.frameLength) * ratio).rounded(.up)) + 16
        guard let converter, let output = AVAudioPCMBuffer(pcmFormat: analyzerFormat, frameCapacity: capacity) else { return }
        var consumed = false
        converter.convert(to: output, error: nil) { _, status in
            status.pointee = consumed ? .noDataNow : .haveData
            defer { consumed = true }
            return consumed ? nil : buffer
        }
        if output.frameLength > 0 { input.yield(AnalyzerInput(buffer: output)) }
    }

    func finish() {
        input.finish()
        Task { [analyzer] in
            do { try await analyzer.finalizeAndFinishThroughEndOfInput() } catch { await analyzer.cancelAndFinishNow() }
        }
    }

    func cancel() {
        resultsTask?.cancel()
        input.finish()
        Task { [analyzer] in await analyzer.cancelAndFinishNow() }
    }
}
