import SwiftUI

/// Các lần "Ghi âm & dịch" đã lưu: nghe lại, sao chép, vuốt để xoá.
struct TranslationHistoryView: View {
    let language: AppLanguage
    @ObservedObject private var history = TranslationHistory.shared

    var body: some View {
        List {
            ForEach(history.records) { record in
                VStack(alignment: .leading, spacing: 6) {
                    Text(record.date, format: .dateTime.day().month().hour().minute())
                        .font(.caption).foregroundStyle(.secondary)
                    Text(record.korean)
                    if !record.translated.isEmpty {
                        Text(record.translated).font(.callout).foregroundStyle(.secondary)
                    }
                    NavigationLink(L.lookupButton(language)) { TextLookupView(language: language, text: record.korean) }
                        .font(.footnote)
                    HStack(spacing: 20) {
                        Button { SpeechService.shared.speak(record.korean) } label: {
                            Label(L.listen(language), systemImage: "speaker.wave.2")
                        }
                        Button {
                            UIPasteboard.general.string = [record.korean, record.translated].filter { !$0.isEmpty }.joined(separator: "\n")
                        } label: { Label(L.copy(language), systemImage: "doc.on.doc") }
                    }
                    .font(.footnote)
                    .buttonStyle(.borderless)
                }
                .padding(.vertical, 4)
            }
            .onDelete(perform: history.delete)
        }
        .listStyle(.plain)
        .overlay { if history.records.isEmpty { Text(L.historyEmpty(language)).foregroundStyle(.secondary) } }
        .navigationTitle(L.historyTitle(language))
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear { SpeechService.shared.stop() }
    }
}
