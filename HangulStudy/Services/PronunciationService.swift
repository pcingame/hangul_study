import AVFoundation
import Speech

/// Ghi âm và nhận diện giọng nói tiếng Hàn để chấm điểm phát âm. Luôn bắt buộc nhận diện
/// hoàn toàn trên máy (`requiresOnDeviceRecognition`) — không gửi giọng nói lên máy chủ.
/// Tự động dừng ghi âm khi im lặng một lúc, tương tự cách các app ghi âm giọng nói thường làm.
@MainActor
final class PronunciationService: NSObject, ObservableObject {
    static let shared = PronunciationService()

    enum AuthorizationStatus {
        case notDetermined, authorized, denied
    }

    /// Mức âm lượng (0…1, đã khuếch đại) được coi là "đang nói" — dưới ngưỡng này tính là im lặng.
    private static let speechLevelThreshold: Float = 0.08
    /// Im lặng liên tục từ sau khi đã nghe thấy tiếng nói bằng ngần này thì tự động dừng ghi âm.
    private static let autoStopSilenceDuration: TimeInterval = 1.2
    /// Giới hạn an toàn: dù vẫn đang nói cũng tự dừng sau ngần này, tránh ghi âm vô hạn.
    private static let defaultMaximumRecordingDuration: TimeInterval = 8
    private var maximumRecordingDuration = PronunciationService.defaultMaximumRecordingDuration
    private var stopsOnSilence = true

    @Published private(set) var isRecording = false
    @Published private(set) var authorizationStatus: AuthorizationStatus = .notDetermined
    /// Mức âm lượng đang ghi, 0…1 — dùng để vẽ thanh mức âm lượng trên UI khi ghi âm.
    @Published private(set) var audioLevel: Float = 0

    /// Máy có hỗ trợ nhận diện tiếng Hàn hoàn toàn trên thiết bị hay không (cần gói ngôn ngữ đã tải,
    /// giống yêu cầu giọng đọc TTS của `SpeechService`).
    let isOnDeviceRecognitionAvailable: Bool

    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "ko-KR"))
    private let audioEngine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    /// Bộ nhận diện đoạn dài của iOS 26; nil thì dùng `request`/`task` ở trên.
    private var longForm: LongFormSession?
    /// Khác nil khi bộ nhận diện đoạn dài đã sẵn sàng (gói tiếng Hàn đã tải xong).
    @Published private(set) var longFormFormat: AVAudioFormat?
    /// Văn bản nhận diện được đến lúc này — cập nhật trực tiếp khi đang ghi để UI hiện chữ ngay.
    @Published private(set) var recognizedText = ""
    /// Các đoạn đã chốt. Từ iOS 18, sau một khoảng ngừng nói, kết quả tạm thời bắt đầu lại từ đầu
    /// thay vì cộng dồn — nên phải tự ghép các đoạn để không mất phần đầu của đoạn nói dài.
    private var committedText = ""
    private var recordingStartedAt: Date?
    private var lastLoudAt: Date?
    private var hasDetectedSpeech = false
    /// Nhận văn bản cuối cùng của lần ghi (bấm dừng hoặc tự dừng).
    private var onFinish: ((String) -> Void)?
    /// Giới hạn thời gian chờ kết quả cuối sau khi đã tắt mic.
    private var finishTimeout: Task<Void, Never>?

    private override init() {
        isOnDeviceRecognitionAvailable = recognizer?.supportsOnDeviceRecognition ?? false
        super.init()
        let center = NotificationCenter.default
        // Cắm/rút tai nghe làm engine tự dừng → mở lại mic, ghi tiếp.
        center.addObserver(forName: .AVAudioEngineConfigurationChange, object: audioEngine, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.resumeAfterRouteChange() }
        }
        // Cuộc gọi đến, Siri… chiếm mic → kết thúc và giữ lại phần đã ghi.
        center.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) { [weak self] note in
            let type = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
            guard type == AVAudioSession.InterruptionType.began.rawValue else { return }
            MainActor.assumeIsolated { self?.finishRecording() }
        }
    }

    /// Chuẩn bị bộ nhận diện đoạn dài (lần đầu phải tải gói tiếng Hàn). Trong lúc chưa xong vẫn ghi
    /// được bằng bộ cũ.
    func prepareLongForm() async {
        guard #available(iOS 26.0, *), longFormFormat == nil else { return }
        longFormFormat = await LongFormTranscriber.prepare()
    }

    /// Xin quyền micro + nhận diện giọng nói (chỉ hỏi lần đầu, hệ thống tự nhớ lựa chọn sau đó).
    func requestAuthorization() async -> Bool {
        let speechStatus = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status)
            }
        }
        guard speechStatus == .authorized else {
            authorizationStatus = .denied
            return false
        }
        let micGranted = await AVAudioApplication.requestRecordPermission()
        authorizationStatus = micGranted ? .authorized : .denied
        return micGranted
    }

    /// Bắt đầu ghi âm + nhận diện trực tiếp; tự động dừng sau khoảng lặng hoặc quá thời lượng tối đa.
    /// - Parameter onFinish: gọi kèm văn bản nhận diện được khi ghi âm kết thúc, dù tự dừng hay
    ///   qua `finishRecording()` — không gọi nếu bị huỷ bằng `stopRecording()`.
    func startRecording(maxDuration: TimeInterval = defaultMaximumRecordingDuration, stopOnSilence: Bool = true, onFinish: ((String) -> Void)? = nil) {
        let longFormFormat = stopOnSilence ? nil : self.longFormFormat
        guard !isRecording, longFormFormat != nil || recognizer?.isAvailable == true else { return }
        maximumRecordingDuration = maxDuration
        stopsOnSilence = stopOnSilence

        stopRecording() // bỏ lần ghi trước nếu còn đang chờ kết quả cuối
        recognizedText = ""
        committedText = ""
        hasDetectedSpeech = false
        lastLoudAt = nil
        recordingStartedAt = Date()
        self.onFinish = onFinish

        do {
            let audioSession = AVAudioSession.sharedInstance()
            if stopOnSilence {
                try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
            } else {
                // Ghi đoạn dài (Ghi âm & dịch): để app khác (nhạc, podcast…) vẫn phát ra loa ngoài
                // và micro thu lại tiếng đó. Không dùng mode `.voiceChat` vì nó khử tiếng loa.
                try audioSession.setCategory(.playAndRecord, mode: .default, options: [.mixWithOthers, .defaultToSpeaker])
            }
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            return
        }

        guard startMic() else { return }
        isRecording = true
        if #available(iOS 26.0, *), let longFormFormat {
            longForm = LongFormTranscriber(analyzerFormat: longFormFormat) { [weak self] text in
                self?.recognizedText = text
            } onEnd: { [weak self] in
                guard let self else { return }
                if self.isRecording {
                    // Bộ mới lỗi giữa chừng: giữ phần đã có, ghi tiếp bằng bộ cũ.
                    self.longForm = nil
                    self.committedText = self.recognizedText
                    self.startTask()
                } else {
                    self.deliver()
                }
            }
        } else {
            startTask()
        }
    }

    private func startMic() -> Bool {
        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.removeTap(onBus: 0)
        // Chưa có đầu vào hợp lệ thì định dạng là 0 Hz, `installTap` sẽ làm crash app.
        guard recordingFormat.sampleRate > 0, recordingFormat.channelCount > 0 else { return false }
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
            if let longForm = self?.longForm { longForm.append(buffer) } else { self?.request?.append(buffer) }
            let level = Self.level(from: buffer)
            Task { @MainActor [weak self] in
                self?.handle(level: level)
            }
        }

        do {
            audioEngine.prepare()
            try audioEngine.start()
            return true
        } catch {
            inputNode.removeTap(onBus: 0)
            return false
        }
    }

    private func resumeAfterRouteChange() {
        guard isRecording, !audioEngine.isRunning else { return }
        guard startMic() else { return finishRecording() }
        if longForm == nil {
            // Một request của bộ cũ chỉ nhận một định dạng âm thanh → mở lượt mới.
            committedText = recognizedText
            task?.cancel()
            startTask()
        }
    }

    private func startTask() {
        guard let recognizer else { return finishRecording() }
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        request.requiresOnDeviceRecognition = isOnDeviceRecognitionAvailable
        // Chấm phát âm: câu/từ ngắn, rời rạc → `.confirmation` nhận diện chính xác hơn.
        // Không tự dừng khi im lặng = ghi đoạn dài tự do → `.dictation` kèm dấu câu (dịch tốt hơn).
        request.taskHint = stopsOnSilence ? .confirmation : .dictation
        request.addsPunctuation = !stopsOnSilence
        self.request = request
        let startedAt = Date()
        task = recognizer.recognitionTask(with: request) { [weak self] result, error in
            guard let self, self.request === request else { return }
            if let result {
                let segment = result.bestTranscription.formattedString
                self.recognizedText = [self.committedText, segment].filter { !$0.isEmpty }.joined(separator: " ")
                // ponytail: coi metadata là dấu hiệu hết một đoạn (hành vi iOS 18); nếu bản iOS sau
                // vừa gửi metadata vừa cộng dồn thì sẽ lặp chữ — khi đó so tiền tố thay vì dựa metadata.
                if result.speechRecognitionMetadata != nil { self.committedText = self.recognizedText }
            }
            guard error != nil || result?.isFinal == true else { return }
            // Bộ nhận diện có thể tự kết thúc (im lặng lâu, lỗi "không nghe thấy gì") trong khi mic
            // vẫn mở — ghi đoạn dài thì mở lượt mới, không thì phần nói sau đó bị mất.
            self.committedText = self.recognizedText
            if self.isRecording, !self.stopsOnSilence, Date().timeIntervalSince(startedAt) > 1 {
                self.startTask()
            } else {
                self.deliver() // lỗi ngay trong 1 giây đầu thì dừng, tránh lặp vô hạn
            }
        }
    }

    /// Dừng mic rồi chờ bộ nhận diện xử lý nốt phần âm thanh cuối trước khi gọi `onFinish`.
    func finishRecording() {
        guard isRecording else { return }
        stopMic()
        let timeout: Duration = longForm == nil ? .seconds(1.5) : .seconds(5)
        finishTimeout = Task { [weak self] in
            try? await Task.sleep(for: timeout)
            if !Task.isCancelled { self?.deliver() }
        }
    }

    /// Huỷ ngay, không trả kết quả (rời màn hình).
    func stopRecording() {
        finishTimeout?.cancel()
        onFinish = nil
        if isRecording { stopMic() }
        task?.cancel()
        task = nil
        request = nil
        longForm?.cancel()
        longForm = nil
    }

    private func stopMic() {
        isRecording = false
        audioLevel = 0
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        longForm?.finish()
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func deliver() {
        let handler = onFinish
        stopRecording()
        handler?(recognizedText)
    }

    /// Cập nhật mức âm lượng cho UI và kiểm tra điều kiện tự dừng — chạy trên main actor mỗi lần
    /// có buffer âm thanh mới (buffer tap chạy trên luồng âm thanh riêng, không phải main thread).
    private func handle(level: Float) {
        guard isRecording else { return }
        audioLevel = level

        let now = Date()
        if level >= Self.speechLevelThreshold {
            hasDetectedSpeech = true
            lastLoudAt = now
        }

        if stopsOnSilence, hasDetectedSpeech, let lastLoudAt, now.timeIntervalSince(lastLoudAt) >= Self.autoStopSilenceDuration {
            finishRecording()
            return
        }
        if let recordingStartedAt, now.timeIntervalSince(recordingStartedAt) >= maximumRecordingDuration {
            finishRecording()
        }
    }

    /// Biên độ trung bình (RMS) của buffer, chuẩn hoá về 0…1 và khuếch đại nhẹ để mức nói chuyện
    /// bình thường cũng lên được mức nhìn thấy rõ trên thanh mức âm lượng.
    private static func level(from buffer: AVAudioPCMBuffer) -> Float {
        guard let channelData = buffer.floatChannelData else { return 0 }
        let frameLength = Int(buffer.frameLength)
        guard frameLength > 0 else { return 0 }

        let samples = channelData[0]
        var sumOfSquares: Float = 0
        for i in 0..<frameLength {
            let sample = samples[i]
            sumOfSquares += sample * sample
        }
        let rms = sqrt(sumOfSquares / Float(frameLength))
        return min(1, rms * 6)
    }
}
