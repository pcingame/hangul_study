import AVFoundation
import MediaPlayer

/// Nghe rảnh tay: đọc lần lượt từ (Hàn) → nghĩa (Việt) → câu ví dụ (Hàn), kể cả khi khoá màn hình.
@MainActor
final class HandsFreePlayer: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    @Published private(set) var index = 0
    @Published private(set) var isPlaying = false

    let words: [Vocab]
    private let synthesizer = AVSpeechSynthesizer()
    private var lastUtterance: AVSpeechUtterance?
    private var commandTargets: [(MPRemoteCommand, Any)] = []
    private var observers: [NSObjectProtocol] = []

    init(words: [Vocab]) {
        self.words = words
        super.init()
        synthesizer.delegate = self
    }

    func toggle() { isPlaying ? pause() : play() }

    func play() {
        guard words.indices.contains(index) else { return }
        SpeechService.shared.stop()
        registerControls()
        // Không trộn với app khác: chỉ như vậy iOS mới hiện nút điều khiển ở màn hình khoá.
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)
        try? AVAudioSession.sharedInstance().setActive(true)
        isPlaying = true
        speakCurrent()
    }

    /// Phát lại từ đầu từ hiện tại khi tiếp tục — mỗi từ chỉ vài giây.
    func pause() {
        isPlaying = false
        lastUtterance = nil
        synthesizer.stopSpeaking(at: .immediate)
        updateNowPlaying()
    }

    func skip(_ step: Int) {
        let target = index + step
        guard words.indices.contains(target) else { return }
        index = target
        if isPlaying { speakCurrent() } else { updateNowPlaying() }
    }

    func stop() {
        pause()
        commandTargets.forEach { $0.0.removeTarget($0.1) }
        commandTargets = []
        observers.forEach(NotificationCenter.default.removeObserver)
        observers = []
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func speakCurrent() {
        lastUtterance = nil
        synthesizer.stopSpeaking(at: .immediate)
        let word = words[index]
        let parts = [(word.word, "ko-KR", 0.8), (word.meaning, "vi-VN", 0.8), (word.example, "ko-KR", 1.5)]
        for (text, voice, pause) in parts {
            let utterance = AVSpeechUtterance(string: text)
            utterance.voice = AVSpeechSynthesisVoice(language: voice)
            utterance.rate = voice == "ko-KR" ? 0.4 : AVSpeechUtteranceDefaultSpeechRate
            utterance.postUtteranceDelay = pause
            lastUtterance = utterance
            synthesizer.speak(utterance)
        }
        updateNowPlaying()
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            guard self.isPlaying, utterance === self.lastUtterance else { return }
            if self.index + 1 < self.words.count {
                self.skip(1)
            } else {
                self.pause()
                self.index = 0
            }
        }
    }

    private func updateNowPlaying() {
        let word = words[index]
        MPNowPlayingInfoCenter.default().nowPlayingInfo = [
            MPMediaItemPropertyTitle: word.word,
            MPMediaItemPropertyArtist: word.meaning,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0
        ]
    }

    private func registerControls() {
        guard commandTargets.isEmpty else { return }
        let center = MPRemoteCommandCenter.shared()
        func on(_ command: MPRemoteCommand, _ action: @escaping @MainActor (HandsFreePlayer) -> Void) {
            let target = command.addTarget { [weak self] _ in
                Task { @MainActor in if let self { action(self) } }
                return .success
            }
            commandTargets.append((command, target))
        }
        on(center.playCommand) { $0.play() }
        on(center.pauseCommand) { $0.pause() }
        on(center.togglePlayPauseCommand) { $0.toggle() }
        on(center.nextTrackCommand) { $0.skip(1) }
        on(center.previousTrackCommand) { $0.skip(-1) }

        let notifications = NotificationCenter.default
        observers = [
            notifications.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) { [weak self] note in
                guard note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt == AVAudioSession.InterruptionType.began.rawValue else { return }
                MainActor.assumeIsolated { self?.pause() }
            },
            // Rút tai nghe thì dừng, tránh đột ngột phát ra loa ngoài.
            notifications.addObserver(forName: AVAudioSession.routeChangeNotification, object: nil, queue: .main) { [weak self] note in
                guard note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt == AVAudioSession.RouteChangeReason.oldDeviceUnavailable.rawValue else { return }
                MainActor.assumeIsolated { self?.pause() }
            }
        ]
    }
}
