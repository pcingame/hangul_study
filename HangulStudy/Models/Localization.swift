import SwiftUI

/// Ngôn ngữ hiển thị của app / App display language.
enum AppLanguage: String, CaseIterable, Identifiable {
    case vi
    case en

    var id: String { rawValue }

    var label: String {
        switch self {
        case .vi: return "Tiếng Việt"
        case .en: return "English"
        }
    }
}

/// Giao diện sáng/tối / App appearance.
enum AppAppearance: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    var label: Bilingual {
        switch self {
        case .system: return Bilingual(vi: "Theo hệ thống", en: "System")
        case .light: return Bilingual(vi: "Sáng", en: "Light")
        case .dark: return Bilingual(vi: "Tối", en: "Dark")
        }
    }
}

/// Một chuỗi song ngữ Việt / Anh.
struct Bilingual: Equatable {
    let vi: String
    let en: String

    func callAsFunction(_ language: AppLanguage) -> String {
        language == .vi ? vi : en
    }
}

/// Toàn bộ chuỗi giao diện, gom một chỗ cho dễ dịch.
enum L {
    static let learnTab = Bilingual(vi: "Học", en: "Learn")
    static let quizTab = Bilingual(vi: "Kiểm tra", en: "Quiz")
    static let writeTab = Bilingual(vi: "Luyện viết", en: "Write")
    static let settingsTab = Bilingual(vi: "Cài đặt", en: "Settings")

    static let learnTitle = Bilingual(vi: "Bảng chữ cái Hangul", en: "Hangul Alphabet")
    static let quizTitle = Bilingual(vi: "Kiểm tra", en: "Quiz")
    static let writeTitle = Bilingual(vi: "Luyện viết", en: "Writing Practice")
    static let settingsTitle = Bilingual(vi: "Cài đặt", en: "Settings")

    static let romanization = Bilingual(vi: "Cách đọc", en: "Romanization")
    static let letterName = Bilingual(vi: "Tên chữ", en: "Letter name")
    static let example = Bilingual(vi: "Ví dụ", en: "Example")
    static let listen = Bilingual(vi: "Nghe", en: "Listen")
    static let close = Bilingual(vi: "Đóng", en: "Close")
    static let listenLetter = Bilingual(vi: "Nghe chữ cái", en: "Listen to letter")
    static let listenWord = Bilingual(vi: "Nghe từ ví dụ", en: "Listen to example")

    static let startQuiz = Bilingual(vi: "Bắt đầu", en: "Start")
    static let quizPrompt = Bilingual(vi: "Chữ này đọc là gì?", en: "How is this letter read?")
    static let nextQuestion = Bilingual(vi: "Câu tiếp theo", en: "Next question")
    static let seeResult = Bilingual(vi: "Xem kết quả", en: "See result")
    static let score = Bilingual(vi: "Điểm", en: "Score")
    static let quizDone = Bilingual(vi: "Hoàn thành!", en: "Completed!")
    static let tryAgain = Bilingual(vi: "Làm lại", en: "Try again")
    static let correct = Bilingual(vi: "Chính xác!", en: "Correct!")
    static let wrong = Bilingual(vi: "Chưa đúng", en: "Not quite")
    static let questionProgress = Bilingual(vi: "Câu", en: "Question")

    static let writeHint = Bilingual(vi: "Viết theo nét mờ bên dưới", en: "Trace over the faint guide below")
    static let clear = Bilingual(vi: "Xóa", en: "Clear")
    static let nextLetter = Bilingual(vi: "Chữ tiếp theo", en: "Next letter")
    static let showGuide = Bilingual(vi: "Hiện nét mẫu", en: "Show guide")

    static let language = Bilingual(vi: "Ngôn ngữ", en: "Language")
    static let appearance = Bilingual(vi: "Giao diện", en: "Appearance")
    static let about = Bilingual(vi: "Giới thiệu", en: "About")
    static let aboutText = Bilingual(
        vi: "App học bảng chữ cái tiếng Hàn: thẻ học, kiểm tra, luyện viết và phát âm.",
        en: "An app to learn the Korean alphabet: flashcards, quizzes, writing practice and pronunciation."
    )
    static let meaning = Bilingual(vi: "Nghĩa", en: "Meaning")
    static let pronunciationTip = Bilingual(vi: "Mẹo phát âm", en: "Pronunciation tip")

    // Tiến độ
    static let progress = Bilingual(vi: "Tiến độ", en: "Progress")
    static let lettersLearned = Bilingual(vi: "Chữ đã thuộc", en: "Letters learned")
    static let resetProgress = Bilingual(vi: "Xóa tiến độ", en: "Reset progress")
    static let resetProgressConfirmTitle = Bilingual(vi: "Xóa toàn bộ tiến độ?", en: "Reset all progress?")
    static let resetProgressConfirmMessage = Bilingual(
        vi: "Thao tác này sẽ xóa tiến độ học của tất cả các chữ và không thể hoàn tác.",
        en: "This clears your learning progress for every letter and cannot be undone."
    )
    static let cancel = Bilingual(vi: "Hủy", en: "Cancel")
    static let learned = Bilingual(vi: "Đã thuộc", en: "Learned")

    // Phát âm
    static let koreanVoiceMissing = Bilingual(
        vi: "Chưa có giọng tiếng Hàn. Vào Cài đặt iOS ▸ Trợ năng ▸ Nội dung nói ▸ Giọng nói để tải.",
        en: "No Korean voice installed. Add one in iOS Settings ▸ Accessibility ▸ Spoken Content ▸ Voices."
    )

    // Onboarding
    static let onboardNext = Bilingual(vi: "Tiếp tục", en: "Next")
    static let onboardStart = Bilingual(vi: "Bắt đầu học", en: "Start learning")
    static let onboard1Title = Bilingual(vi: "Hangul là bảng chữ cái", en: "Hangul is an alphabet")
    static let onboard1Body = Bilingual(
        vi: "Không giống chữ Hán, Hangul chỉ có 24 chữ cái cơ bản. Học vài giờ là đọc được.",
        en: "Unlike Chinese characters, Hangul has just 24 basic letters. A few hours and you can read."
    )
    static let onboard2Title = Bilingual(vi: "Ghép thành khối âm tiết", en: "Letters form syllable blocks")
    static let onboard2Body = Bilingual(
        vi: "Các chữ cái xếp thành khối: ㄱ + ㅏ → 가. Mỗi khối là một âm tiết.",
        en: "Letters stack into blocks: ㄱ + ㅏ → 가. Each block is one syllable."
    )
    static let onboard3Title = Bilingual(vi: "Nghe và luyện tập", en: "Listen and practice")
    static let onboard3Body = Bilingual(
        vi: "Chạm để nghe cách đọc, làm quiz và luyện viết. Tiến độ được lưu và nhắc ôn lại.",
        en: "Tap to hear pronunciation, take quizzes, practice writing. Progress is saved and scheduled for review."
    )

    // Lọc bảng chữ cái
    static let learnFilterAll = Bilingual(vi: "Tất cả", en: "All")
    static let learnFilterRemaining = Bilingual(vi: "Chưa thuộc", en: "Not learned")
    static let learnAllLearned = Bilingual(vi: "Bạn đã thuộc hết bảng chữ cái! 🎉",
                                           en: "You've learned every letter! 🎉")

    // Quiz
    static let quizReviewMissed = Bilingual(vi: "Cần ôn lại", en: "Review these")
    static let quizPerfect = Bilingual(vi: "Tuyệt vời — đúng tất cả!", en: "Perfect — every answer correct!")
    static let quizModeSeeLetter = Bilingual(vi: "Nhìn chữ", en: "See letter")
    static let quizModeHearSound = Bilingual(vi: "Nghe âm", en: "Hear sound")
    static let quizScopeAll = Bilingual(vi: "Tất cả", en: "All")
    static let quizScopeDue = Bilingual(vi: "Cần ôn", en: "Due for review")
    static let quizPromptHear = Bilingual(vi: "Đây là chữ nào?", en: "Which letter is this?")
    static let quizPlaySound = Bilingual(vi: "Nghe lại", en: "Play again")
    static let quizNothingDue = Bilingual(vi: "Không có chữ nào cần ôn. Quay lại sau nhé!", en: "Nothing to review right now. Come back later!")
    static let quizScopeLabel = Bilingual(vi: "Phạm vi", en: "Scope")

    // Ghép chữ
    static let buildTab = Bilingual(vi: "Ghép chữ", en: "Build")
    static let buildTitle = Bilingual(vi: "Ghép âm tiết", en: "Build a syllable")
    static let buildInitial = Bilingual(vi: "Phụ âm đầu", en: "Initial consonant")
    static let buildMedial = Bilingual(vi: "Nguyên âm", en: "Vowel")
    static let buildFinal = Bilingual(vi: "Phụ âm cuối", en: "Final consonant")
    static let buildNoFinal = Bilingual(vi: "Không", en: "None")
    static let listenSyllable = Bilingual(vi: "Nghe âm tiết", en: "Listen to syllable")

    // Luyện viết
    static let showStrokes = Bilingual(vi: "Xem cách viết", en: "Show strokes")
    static let tapToReplay = Bilingual(vi: "Chạm để xem lại", en: "Tap to replay")
    static let checkWriting = Bilingual(vi: "Chấm điểm", en: "Check")
    static let writingScoreGreat = Bilingual(vi: "Rất tốt! 🎉", en: "Great job! 🎉")
    static let writingScoreOk = Bilingual(vi: "Khá ổn, viết lại cho quen nét nhé", en: "Not bad — trace it again to get the strokes smoother")
    static let writingScoreLow = Bilingual(vi: "Chưa khớp lắm, thử theo đúng nét mẫu nhé", en: "Doesn't match yet — try to follow the guide's strokes")
    static let writingScoreEmpty = Bilingual(vi: "Viết chữ vào ô trước đã nhé", en: "Write the letter in the box first")

    // Tham khảo (quy tắc phát âm, số đếm)
    static let referenceTab = Bilingual(vi: "Tham khảo", en: "Reference")
    static let referenceTitle = Bilingual(vi: "Tham khảo thêm", en: "More to learn")
    static let pronunciationRulesTitle = Bilingual(vi: "Quy tắc phát âm", en: "Pronunciation rules")
    static let pronunciationRulesSubtitle = Bilingual(vi: "Phụ âm cuối & nối âm", en: "Batchim & liaison")
    static let numbersTitle = Bilingual(vi: "Số đếm", en: "Numbers")
    static let numbersSubtitle = Bilingual(vi: "Hán-Hàn & thuần Hàn", en: "Sino-Korean & native")

    static let batchimSectionTitle = Bilingual(vi: "Quy tắc âm cuối (받침)", en: "Final-consonant rule (받침)")
    static let batchimSectionBody = Bilingual(
        vi: "28 phụ âm cuối chỉ đọc thành 7 âm đại diện — chạm một nhóm để nghe âm đó.",
        en: "All 28 possible final consonants collapse into just 7 sounds — tap a group to hear it."
    )
    static let liaisonSectionTitle = Bilingual(vi: "Nối âm (연음)", en: "Liaison (연음)")
    static let liaisonSectionBody = Bilingual(
        vi: "Khi âm tiết sau bắt đầu bằng ㅇ, phụ âm cuối của âm tiết trước nối sang làm phụ âm đầu.",
        en: "When the next syllable starts with ㅇ, the previous syllable's final consonant carries over as its initial sound."
    )

    static let numbersSino = Bilingual(vi: "Hán-Hàn", en: "Sino-Korean")
    static let numbersNative = Bilingual(vi: "Thuần Hàn", en: "Native Korean")
    static let numbersSinoHint = Bilingual(vi: "đếm số, tiền, ngày, số điện thoại", en: "counting, money, dates, phone numbers")
    static let numbersNativeHint = Bilingual(vi: "đếm đồ vật, tuổi (chỉ tới 99)", en: "counting objects, age (up to 99 only)")

    // Kiểm tra kiểu gõ đáp án
    static let quizModeType = Bilingual(vi: "Gõ đáp án", en: "Type answer")
    static let quizTypePrompt = Bilingual(vi: "Chữ này đọc là gì? Gõ cách đọc:", en: "How is this letter read? Type it:")
    static let quizTypePlaceholder = Bilingual(vi: "cách đọc...", en: "romanization...")
    static let checkAnswer = Bilingual(vi: "Kiểm tra", en: "Check")

    // Chấm điểm phát âm
    static let pronunciationCheckTitle = Bilingual(vi: "Kiểm tra phát âm", en: "Check your pronunciation")
    static let recordPronunciation = Bilingual(vi: "Ghi âm", en: "Record")
    static let stopRecording = Bilingual(vi: "Dừng & chấm điểm", en: "Stop & score")
    static let youSaid = Bilingual(vi: "Bạn đọc", en: "You said")
    static let pronunciationScoreGreat = Bilingual(vi: "Phát âm chuẩn! 🎉", en: "Great pronunciation! 🎉")
    static let pronunciationScoreOk = Bilingual(vi: "Khá ổn, luyện thêm cho chuẩn nhé", en: "Not bad — keep practicing for a closer match")
    static let pronunciationScoreLow = Bilingual(vi: "Chưa khớp lắm, nghe lại rồi thử lại nhé", en: "Doesn't match yet — listen again and try once more")
    static let pronunciationEmpty = Bilingual(vi: "Không nghe rõ, thử lại nhé", en: "Couldn't make out what you said — try again")
    static let pronunciationPermissionDenied = Bilingual(
        vi: "Cần quyền micro và nhận diện giọng nói để chấm điểm phát âm. Bật trong Cài đặt iOS ▸ Quyền riêng tư.",
        en: "Microphone and speech recognition access are needed to score pronunciation. Enable them in iOS Settings ▸ Privacy."
    )
    static let pronunciationOnDeviceUnavailable = Bilingual(
        vi: "Thiết bị này chưa hỗ trợ nhận diện giọng nói tiếng Hàn ngay trên máy.",
        en: "This device doesn't support on-device Korean speech recognition yet."
    )
    static let pronunciationTargetLabel = Bilingual(vi: "Đọc theo", en: "Say")
    static let pronunciationTargetLetterName = Bilingual(vi: "Tên chữ", en: "Letter name")
    static let pronunciationTargetExampleWord = Bilingual(vi: "Từ ví dụ", en: "Example word")

    // Từ vựng & ngữ pháp
    static let studyTab = Bilingual(vi: "Từ vựng", en: "Vocabulary")
    static let studyTitle = Bilingual(vi: "Giáo trình", en: "Course")
    static let studyVocabulary = Bilingual(vi: "Từ vựng", en: "Words")
    static let studyVocabQuiz = Bilingual(vi: "Ôn từ", en: "Quiz")
    static let studyGrammar = Bilingual(vi: "Ngữ pháp", en: "Grammar")
    static let studyExercises = Bilingual(vi: "Bài tập", en: "Exercises")
    static let studyUnit = Bilingual(vi: "Bài", en: "Unit")
    static let studyAllUnits = Bilingual(vi: "Tất cả", en: "All")
    static let studyFlashcards = Bilingual(vi: "Thẻ", en: "Cards")
    static let studyDue = Bilingual(vi: "Cần ôn", en: "Due")
    static let retryMissed = Bilingual(vi: "Làm lại câu sai", en: "Retry missed")
    static let flashcardLearned = Bilingual(vi: "Đã thuộc", en: "Got it")
    static let flashcardAgain = Bilingual(vi: "Chưa thuộc", en: "Not yet")
    static let flashcardTapToFlip = Bilingual(vi: "Chạm để lật thẻ", en: "Tap to flip")
    static let studyList = Bilingual(vi: "Danh sách", en: "List")
    static let studyLessons = Bilingual(vi: "Bài học", en: "Lessons")
    static let studyFilter = Bilingual(vi: "Bộ lọc", en: "Filter")
    static let studyLessonFilter = Bilingual(vi: "Giáo trình Seoul", en: "Seoul course")
    static let flashcardSwipeHint = Bilingual(vi: "Vuốt phải: đã thuộc · Vuốt trái: chưa thuộc", en: "Swipe right: got it · Swipe left: not yet")
    static let studyGroup = Bilingual(vi: "Nhóm", en: "Set")
    static let studyOther = Bilingual(vi: "Khác", en: "Other")
    static let studyEmpty = Bilingual(vi: "Chưa có nội dung cho mục này", en: "Nothing here yet")

    // Ghi âm & dịch
    static let speechTranslateTitle = Bilingual(vi: "Ghi âm & dịch", en: "Record & translate")
    static let tapToRecord = Bilingual(vi: "Chạm để ghi âm", en: "Tap to record")
    static let stopToTranslate = Bilingual(vi: "Dừng & dịch", en: "Stop & translate")
    static let translation = Bilingual(vi: "Bản dịch", en: "Translation")
    static let translationFailed = Bilingual(
        vi: "Không dịch được. Kiểm tra gói ngôn ngữ đã tải chưa, rồi thử lại.",
        en: "Couldn't translate. Make sure the language pack is downloaded, then try again."
    )

    // Kiểm tra kiểu đọc to (chấm điểm phát âm)
    static let quizModePronounce = Bilingual(vi: "Phát âm", en: "Pronounce")
    static let quizPronouncePrompt = Bilingual(vi: "Đọc to:", en: "Say it aloud:")

    // Ôn tập hôm nay, luyện tập, lịch sử dịch
    static let todayTitle = Bilingual(vi: "Ôn tập hôm nay", en: "Today's review")
    static let todayDue = Bilingual(vi: "mục đến hạn ôn", en: "items due")
    static let todayNew = Bilingual(vi: "Học 10 mục mới", en: "Learn 10 new items")
    static let streak = Bilingual(vi: "Chuỗi ngày học", en: "Day streak")
    static let reminderToggle = Bilingual(vi: "Nhắc học mỗi ngày", en: "Daily reminder")
    static let reminderTime = Bilingual(vi: "Giờ nhắc", en: "Time")
    static let reminderBody = Bilingual(vi: "Dành vài phút ôn tiếng Hàn nhé!", en: "Take a few minutes to review your Korean!")
    static let reminderDenied = Bilingual(vi: "Chưa được phép gửi thông báo. Bật trong Cài đặt iOS ▸ Thông báo ▸ Hangul Study.", en: "Notifications are off. Turn them on in iOS Settings ▸ Notifications ▸ Hangul Study.")
    static let studyPractice = Bilingual(vi: "Luyện", en: "Practice")
    static let speakTitle = Bilingual(vi: "Nói theo câu", en: "Speak sentences")
    static let speakSubtitle = Bilingual(vi: "Nghe câu mẫu, nói lại, xem chỗ chưa khớp", en: "Listen, repeat, and see what didn't match")
    static let speakScoreNote = Bilingual(vi: "Điểm dựa trên chữ máy nghe được, không đo ngữ điệu.", en: "Scored on the words the device heard, not intonation.")
    static let machineHeard = Bilingual(vi: "Máy nghe được", en: "Device heard")
    static let dictationTitle = Bilingual(vi: "Nghe chép chính tả", en: "Dictation")
    static let dictationSubtitle = Bilingual(vi: "Nghe rồi gõ lại bằng tiếng Hàn", en: "Listen, then type it in Korean")
    static let dictationWord = Bilingual(vi: "Từ", en: "Word")
    static let dictationSentence = Bilingual(vi: "Câu", en: "Sentence")
    static let dictationPlaceholder = Bilingual(vi: "Gõ những gì bạn nghe được", en: "Type what you hear")
    static let dictationKeyboardHint = Bilingual(vi: "Cần bàn phím tiếng Hàn: Cài đặt iOS ▸ Cài đặt chung ▸ Bàn phím.", en: "Needs a Korean keyboard: iOS Settings ▸ General ▸ Keyboard.")
    static let handsFreeTitle = Bilingual(vi: "Nghe rảnh tay", en: "Hands-free listening")
    static let handsFreeSubtitle = Bilingual(vi: "Phát lần lượt từ, nghĩa và câu ví dụ", en: "Plays each word, its meaning and an example")
    static let handsFreeHint = Bilingual(vi: "Vẫn phát khi khoá màn hình.", en: "Keeps playing with the screen locked.")
    static let previousWord = Bilingual(vi: "Từ trước", en: "Previous word")
    static let nextWord = Bilingual(vi: "Từ tiếp theo", en: "Next word")
    static let startPlayback = Bilingual(vi: "Phát", en: "Play")
    static let pausePlayback = Bilingual(vi: "Tạm dừng", en: "Pause")
    static let correctAnswer = Bilingual(vi: "Đúng", en: "Correct")
    static let wrongAnswer = Bilingual(vi: "Sai", en: "Incorrect")
    static let copy = Bilingual(vi: "Sao chép", en: "Copy")
    static let historyTitle = Bilingual(vi: "Lịch sử dịch", en: "Translation history")
    static let historyEmpty = Bilingual(vi: "Chưa có bản ghi nào", en: "No recordings yet")

    // Chụp ảnh tra bài
    static let photoTitle = Bilingual(vi: "Tra câu", en: "Look up")
    static let photoIntro = Bilingual(vi: "Chụp trang sách, đề bài hoặc gõ câu, rồi chạm vào câu để xem bản dịch, từ vựng và ngữ pháp.", en: "Take a photo of a page or type a sentence, then tap a sentence to see its translation, words and grammar.")
    static let photoScan = Bilingual(vi: "Chụp ảnh", en: "Take photo")
    static let photoPick = Bilingual(vi: "Chọn từ thư viện", en: "Choose from library")
    static let photoPrivacy = Bilingual(vi: "Ảnh được xử lý ngay trên máy và không được lưu lại. Chữ in rõ nhận tốt hơn chữ viết tay.", en: "Photos are processed on your device and not saved. Clear print works better than handwriting.")
    static let photoNoText = Bilingual(vi: "Không tìm thấy chữ Hàn trong ảnh. Thử chụp gần và rõ hơn.", en: "No Korean text found. Try a closer, clearer photo.")
    static let photoWholePage = Bilingual(vi: "Cả trang", en: "Whole page")
    static let photoNoMatch = Bilingual(vi: "Không có từ nào trong giáo trình khớp với câu này.", en: "No course words match this sentence.")
    static let photoMeaningNote = Bilingual(
        vi: "Nghĩa lấy theo giáo trình, trong câu có thể khác (눈: mắt / tuyết). Đối chiếu với bản dịch.",
        en: "Meanings come from the course and may differ in context (눈: eye / snow). Check against the translation."
    )
    static let photoTranslationNeedsUpdate = Bilingual(vi: "Bản dịch cần iOS 18 trở lên.", en: "Translation needs iOS 18 or later.")

    // Xếp câu, thống kê, tra câu
    static let builderTitle = Bilingual(vi: "Xếp câu", en: "Build sentences")
    static let builderSubtitle = Bilingual(vi: "Xếp các từ thành câu đúng nghĩa", en: "Arrange the words to match the meaning")
    static let builderDifferent = Bilingual(vi: "Khác câu mẫu", en: "Different from the sample")
    static let builderOrderNote = Bilingual(vi: "Tiếng Hàn có thể đổi trật tự một số từ, nên câu của bạn chưa chắc đã sai.", en: "Korean word order is flexible, so your sentence may still be fine.")
    static let studyWeak = Bilingual(vi: "Hay sai", en: "Often missed")
    static let statsTitle = Bilingual(vi: "Thống kê", en: "Statistics")
    static let statsWordsLearned = Bilingual(vi: "Từ đã thuộc", en: "Words learned")
    static let statsAccuracy = Bilingual(vi: "Tỉ lệ đúng", en: "Accuracy")
    static let statsChart = Bilingual(vi: "Số câu đã làm, 14 ngày qua", en: "Answers in the last 14 days")
    static let statsDay = Bilingual(vi: "Ngày", en: "Day")
    static let statsAnswers = Bilingual(vi: "Số câu", en: "Answers")
    static let statsWrong = Bilingual(vi: "Sai", en: "Missed")
    static let statsNoWeak = Bilingual(vi: "Chưa có mục nào hay sai", en: "Nothing missed yet")
    static let lookupPlaceholder = Bilingual(vi: "Gõ hoặc dán câu tiếng Hàn", en: "Type or paste Korean")
    static let lookupButton = Bilingual(vi: "Tra câu này", en: "Look this up")
    static let lookupAdd = Bilingual(vi: "Thêm các từ này vào lịch ôn", en: "Add these words to review")
    static let lookupAdded = Bilingual(vi: "Đã thêm vào lịch ôn", en: "Added to review")
}
