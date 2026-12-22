import PhotosUI
import SwiftUI
import Translation
import VisionKit

/// Chụp (hoặc chọn) ảnh đề bài → đọc chữ Hàn trên máy → chạm vào câu để tra.
struct PhotoLookupView: View {
    let language: AppLanguage

    @State private var lines: [String] = []
    @State private var scanned = false
    @State private var isReading = false
    @State private var showCamera = false
    @State private var picked: PhotosPickerItem?
    @State private var typed = ""

    var body: some View {
        List {
            Section {
                if VNDocumentCameraViewController.isSupported {
                    Button { showCamera = true } label: { Label(L.photoScan(language), systemImage: "camera") }
                }
                PhotosPicker(selection: $picked, matching: .images) {
                    Label(L.photoPick(language), systemImage: "photo.on.rectangle")
                }
            } header: {
                Text(L.photoIntro(language)).textCase(nil)
            } footer: {
                Text(L.photoPrivacy(language))
            }
            .disabled(isReading)

            Section {
                TextField(L.lookupPlaceholder(language), text: $typed, axis: .vertical).lineLimit(1...5)
                NavigationLink(L.lookupButton(language)) { TextLookupView(language: language, text: typed) }
                    .disabled(!TextScanner.containsHangul(typed))
            }

            if isReading {
                ProgressView().frame(maxWidth: .infinity)
            } else if !lines.isEmpty {
                Section {
                    if lines.count > 1 {
                        NavigationLink(L.photoWholePage(language)) { TextLookupView(language: language, text: lines.joined(separator: "\n")) }
                            .bold()
                    }
                    ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                        NavigationLink(line) { TextLookupView(language: language, text: line) }
                    }
                }
            } else if scanned {
                Text(L.photoNoText(language)).foregroundStyle(.secondary)
            }
        }
        .navigationTitle(L.photoTitle(language))
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $showCamera) {
            DocumentCamera { images in
                showCamera = false
                if !images.isEmpty { read(images) }
            }
            .ignoresSafeArea()
        }
        .onChange(of: picked) { _, item in
            guard let item else { return }
            picked = nil // để chọn lại đúng ảnh đó vẫn chạy
            Task {
                let data = try? await item.loadTransferable(type: Data.self)
                read([data.flatMap(UIImage.init(data:))].compactMap { $0 })
            }
        }
    }

    private func read(_ images: [UIImage]) {
        isReading = true
        lines = []
        Task {
            for image in images {
                guard let cgImage = image.cgImage else { continue }
                lines += await TextScanner.koreanLines(in: cgImage, orientation: CGImagePropertyOrientation(image.imageOrientation))
            }
            scanned = true
            isReading = false
        }
    }
}

/// Bản dịch, từ vựng và ngữ pháp của một đoạn tiếng Hàn.
struct TextLookupView: View {
    let language: AppLanguage
    let text: String

    @State private var result: KoreanLookup.Result?
    @State private var added = false

    var body: some View {
        List {
            Section {
                Text(text).font(.title3).textSelection(.enabled)
                Button { SpeechService.shared.speak(text) } label: { Label(L.listen(language), systemImage: "speaker.wave.2.fill") }
            }

            Section(L.translation(language)) {
                if #available(iOS 18.0, *) {
                    TranslatedText(language: language, text: text)
                } else {
                    Text(L.photoTranslationNeedsUpdate(language)).foregroundStyle(.secondary)
                }
            }

            if let result {
                Section {
                    if result.words.isEmpty { Text(L.photoNoMatch(language)).foregroundStyle(.secondary) }
                    ForEach(result.words) { word in
                        Button { SpeechService.shared.speak(word.word) } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(word.word)
                                Text("\(word.reading) · \(word.meaning)").font(.subheadline).foregroundStyle(.secondary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    if !result.words.isEmpty {
                        Button {
                            result.words.forEach { ProgressStore.vocab.addToReview(key: $0.word) }
                            added = true
                        } label: {
                            Label(added ? L.lookupAdded(language) : L.lookupAdd(language), systemImage: added ? "checkmark" : "plus.circle")
                        }
                        .disabled(added)
                    }
                } header: {
                    Text(L.studyVocabulary(language))
                } footer: {
                    if !result.words.isEmpty { Text(L.photoMeaningNote(language)) }
                }
                if !result.grammar.isEmpty {
                    Section(L.studyGrammar(language)) {
                        ForEach(result.grammar) { point in
                            NavigationLink { GrammarDetailView(point: point) } label: {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(point.title)
                                    Text(point.explanation).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                                }
                            }
                        }
                    }
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .task { if result == nil { result = KoreanLookup.lookup(text) } }
        .onDisappear { SpeechService.shared.stop() }
    }
}

@available(iOS 18.0, *)
private struct TranslatedText: View {
    let language: AppLanguage
    let text: String

    @State private var translated: String?
    @State private var failed = false

    var body: some View {
        Group {
            if let translated {
                Text(translated).textSelection(.enabled)
            } else if failed {
                Text(L.translationFailed(language)).foregroundStyle(.secondary)
            } else {
                ProgressView()
            }
        }
        .translationTask(source: .init(identifier: "ko"), target: .init(identifier: language == .vi ? "vi" : "en")) { session in
            do { translated = try await session.translate(text).targetText } catch { failed = true }
        }
    }
}

/// Camera quét tài liệu của hệ thống: tự căn khung và nắn thẳng trang nên đọc chữ chính xác hơn.
private struct DocumentCamera: UIViewControllerRepresentable {
    /// Rỗng khi người dùng huỷ hoặc camera lỗi.
    let onFinish: ([UIImage]) -> Void

    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let controller = VNDocumentCameraViewController()
        controller.delegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ controller: VNDocumentCameraViewController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(onFinish: onFinish) }

    final class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate {
        let onFinish: ([UIImage]) -> Void
        init(onFinish: @escaping ([UIImage]) -> Void) { self.onFinish = onFinish }

        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
            onFinish((0..<scan.pageCount).map(scan.imageOfPage))
        }
        func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) { onFinish([]) }
        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFailWithError error: Error) { onFinish([]) }
    }
}

private extension CGImagePropertyOrientation {
    init(_ orientation: UIImage.Orientation) {
        switch orientation {
        case .down: self = .down
        case .left: self = .left
        case .right: self = .right
        case .upMirrored: self = .upMirrored
        case .downMirrored: self = .downMirrored
        case .leftMirrored: self = .leftMirrored
        case .rightMirrored: self = .rightMirrored
        default: self = .up
        }
    }
}
