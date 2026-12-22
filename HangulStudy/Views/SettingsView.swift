import SwiftUI

struct SettingsView: View {
    @AppStorage("appLanguage") private var languageRaw = AppLanguage.vi.rawValue
    @AppStorage("appAppearance") private var appearanceRaw = AppAppearance.system.rawValue

    @ObservedObject private var progress = ProgressStore.shared
    @State private var showResetConfirm = false
    @AppStorage("reminderOn") private var reminderOn = false
    /// Giờ nhắc, tính bằng phút từ nửa đêm (mặc định 20:00).
    @AppStorage("reminderMinutes") private var reminderMinutes = 20 * 60
    @State private var reminderDenied = false

    private var language: AppLanguage {
        AppLanguage(rawValue: languageRaw) ?? .vi
    }

    private var reminderTime: Binding<Date> {
        Binding {
            Calendar.current.date(bySettingHour: reminderMinutes / 60, minute: reminderMinutes % 60, second: 0, of: Date()) ?? Date()
        } set: {
            let time = Calendar.current.dateComponents([.hour, .minute], from: $0)
            reminderMinutes = (time.hour ?? 0) * 60 + (time.minute ?? 0)
        }
    }

    private func updateReminder() {
        guard reminderOn else { return DailyReminder.cancel() }
        reminderDenied = false
        Task {
            if await !DailyReminder.schedule(minutes: reminderMinutes, language: language) {
                reminderOn = false
                reminderDenied = true
            }
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(L.progress(language)) {
                    LabeledContent(L.lettersLearned(language),
                                   value: "\(progress.learnedCount) / \(HangulData.all.count)")
                    Button(L.resetProgress(language), role: .destructive) {
                        showResetConfirm = true
                    }
                }

                Section {
                    Toggle(L.reminderToggle(language), isOn: $reminderOn)
                    if reminderOn {
                        DatePicker(L.reminderTime(language), selection: reminderTime, displayedComponents: .hourAndMinute)
                    }
                } footer: {
                    if reminderDenied { Text(L.reminderDenied(language)) }
                }

                Section(L.language(language)) {
                    Picker(L.language(language), selection: $languageRaw) {
                        ForEach(AppLanguage.allCases) { lang in
                            Text(lang.label).tag(lang.rawValue)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }

                Section(L.appearance(language)) {
                    Picker(L.appearance(language), selection: $appearanceRaw) {
                        ForEach(AppAppearance.allCases) { appearance in
                            Text(appearance.label(language)).tag(appearance.rawValue)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }

                Section(L.about(language)) {
                    Text(L.aboutText(language))
                        .font(.callout)
                    LabeledContent("Hangul Study", value: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "")
                }
            }
            .navigationTitle(L.settingsTitle(language))
            // Đặt lại lịch khi bật/tắt, đổi giờ hoặc đổi ngôn ngữ (nội dung thông báo theo ngôn ngữ).
            .onChange(of: "\(reminderOn)|\(reminderMinutes)|\(languageRaw)") { updateReminder() }
            .confirmationDialog(L.resetProgressConfirmTitle(language),
                                 isPresented: $showResetConfirm,
                                 titleVisibility: .visible) {
                Button(L.resetProgress(language), role: .destructive) {
                    progress.reset()
                }
                Button(L.cancel(language), role: .cancel) {}
            } message: {
                Text(L.resetProgressConfirmMessage(language))
            }
        }
    }
}

#Preview {
    SettingsView()
}
