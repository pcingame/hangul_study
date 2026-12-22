import ImageIO
import Vision

/// Đọc chữ tiếng Hàn trong ảnh bằng Vision, hoàn toàn trên máy.
enum TextScanner {
    /// Các dòng có chữ Hàn, theo thứ tự đọc. Chạy ngoài main thread vì mất tới vài giây.
    static func koreanLines(in image: CGImage, orientation: CGImagePropertyOrientation = .up) async -> [String] {
        await Task.detached(priority: .userInitiated) {
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.recognitionLanguages = ["ko-KR", "en-US"]
            request.usesLanguageCorrection = true
            try? VNImageRequestHandler(cgImage: image, orientation: orientation).perform([request])
            return (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }.filter(containsHangul)
        }.value
    }

    static func containsHangul(_ text: String) -> Bool {
        text.unicodeScalars.contains { (0xAC00...0xD7A3).contains($0.value) }
    }
}
