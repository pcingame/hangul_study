# Release notes — HangulStudy

Bản đang chuẩn bị: **1.4 (build 7)**, thay cho build 6 (chưa có tra câu, xếp câu, thống kê). IPA tại `build/ipa-1.4-7/HangulStudy.ipa`, archive tại `build/HangulStudy-1.4-7.xcarchive` (không nằm trong git, chưa upload).

## 1.4 (build 7) — Luyện tập hằng ngày

> Nếu 1.3 chưa lên App Store, nối thêm phần "What's New" của 1.3 bên dưới vào bản này.

### Nội dung "What's New" cho App Store

**Tiếng Việt**

```
• Ôn tập hôm nay: một nút gom chữ cái và từ vựng đến hạn, kèm chuỗi ngày học. Có thể bật nhắc học mỗi ngày trong Cài đặt.
• Nói theo câu: nghe câu mẫu, nói lại và xem những chỗ máy nghe chưa khớp.
• Nghe chép chính tả: nghe từ hoặc câu rồi gõ lại bằng tiếng Hàn.
• Nghe rảnh tay: phát lần lượt từ, nghĩa và câu ví dụ, kể cả khi khoá màn hình.
• Widget "Từ vựng mỗi ngày" cho màn hình chính và màn hình khoá.
• Tra câu: chụp trang sách, dán hoặc gõ câu tiếng Hàn để xem bản dịch, từ vựng và ngữ pháp.
• Xếp câu: xếp các từ thành câu đúng nghĩa.
• Thống kê học tập và bộ lọc "Hay sai".
• Ghi âm & dịch: ghi đoạn dài ổn định hơn, không mất chữ cuối, có lịch sử để xem lại.
```

**English**

```
• Today's review: one button gathers the letters and words that are due, with a day streak. Turn on a daily reminder in Settings.
• Speak sentences: listen, repeat, and see which parts the device didn't match.
• Dictation: listen to a word or sentence and type it in Korean.
• Hands-free listening: plays each word, its meaning and an example, even with the screen locked.
• Word of the day widget for the Home Screen and Lock Screen.
• Look up: photograph a page, paste or type Korean to see its translation, words and grammar.
• Build sentences: arrange the words to match the meaning.
• Study statistics and an "Often missed" filter.
• Record & translate: more reliable long recordings, no more lost last words, and a history to look back on.
```

### Thay đổi chi tiết

**Ghi âm**
- "Ghi âm & dịch" dùng SpeechAnalyzer trên iOS 26+; máy cũ hơn, hoặc khi gói tiếng Hàn chưa tải xong, dùng `SFSpeechRecognizer`.
- Khi dừng thì chờ kết quả cuối thay vì huỷ ngay (trước đây mất mấy chữ cuối).
- Tự ghi tiếp khi cắm/rút tai nghe; có cuộc gọi hoặc Siri thì dừng và giữ phần đã ghi; giữ màn hình sáng khi đang ghi.
- Lịch sử dịch: 50 bản gần nhất, chỉ lưu chữ, không lưu âm thanh.

**Học và luyện**
- Ôn tập hôm nay: lượt 10 câu, mục đến hạn trước, thiếu thì thêm mục mới. Chuỗi ngày tính khi trả lời quiz, thẻ, chính tả hoặc nói theo câu; bài tập ngữ pháp chưa được tính.
- Tab Từ vựng có thêm mục "Luyện": nói theo câu, nghe chép, nghe rảnh tay, đều theo bộ lọc bài đang chọn. Câu có chữ số không dùng cho nói và chép.
- Điểm nói theo câu dựa trên chữ máy nghe được, không đo ngữ điệu.

**Tra câu, xếp câu, thống kê**
- Xếp câu (Từ vựng ▸ Luyện): xếp các từ của câu ví dụ theo nghĩa. Khác câu mẫu thì báo "khác", không báo "sai", vì trật tự từ tiếng Hàn linh hoạt.
- Thống kê (chạm thanh tiến độ ở tab Học): chuỗi ngày, tỉ lệ đúng, số câu 14 ngày qua, mục hay sai. Số câu mỗi ngày chỉ được ghi từ bản này trở đi.
- Bộ lọc "Hay sai" cho từ vựng, dùng được với danh sách, thẻ, quiz và mục Luyện.
- Tra câu: ngoài ảnh, có thể gõ/dán hoặc tra từ lịch sử dịch; thêm từ tra được vào lịch ôn.
- Sửa câu ví dụ của từ 구 ("구 시" sai, giờ đọc bằng số thuần Hàn).
- Nút máy ảnh ở tab Từ vựng: chụp hoặc chọn ảnh, đọc chữ Hàn trên máy, chạm vào câu để xem bản dịch (iOS 18+), từ vựng và ngữ pháp trong giáo trình. Không tự giải bài.
- Tra được từ đã chia và có trợ từ; tự kiểm trên câu ví dụ của giáo trình: 964/986.

**Khác**
- Target mới `HangulStudyWidget` (`com.koreastudy.HangulStudy.Widget`). Nội dung widget chỉ có tiếng Việt.
- Mục Giới thiệu trong Cài đặt hiện đúng số phiên bản (trước đây luôn là 1.0).

### Ảnh hưởng quyền riêng tư & quyền truy cập
- **Thông báo:** quyền mới, chỉ hỏi khi người dùng bật nhắc học. Thông báo cục bộ, không có máy chủ.
- **Camera** (`NSCameraUsageDescription`): quyền mới, chỉ dùng khi chụp ảnh tra câu. Ảnh không được lưu hay gửi đi. Chọn ảnh từ thư viện không cần xin quyền.
- **Âm thanh nền** (`UIBackgroundModes: audio`): dùng cho "Nghe rảnh tay".
- Nhận diện giọng nói nay **luôn** chạy trên máy. Trước đây máy không hỗ trợ tiếng Hàn tại chỗ có thể gửi giọng nói lên máy chủ Apple; giờ các máy đó không chấm được phát âm.
- Mô tả quyền micro và nhận diện giọng nói có nhắc thêm phần dịch.
- Lịch sử dịch, chuỗi ngày và giờ nhắc nằm trong `UserDefaults` trên máy. App Privacy giữ nguyên: **Data Not Collected**.
- `docs/privacy.html` đã viết lại cho khớp; chỉ lên trang công khai sau khi gộp vào `main` và push.

### Ghi chú gửi App Review (nối thêm vào Notes hiện có)
```
Version 1.4 adds the audio background mode. It is used by Hands-free listening (Words tab > Practice > Hands-free listening), which reads vocabulary aloud continuously with the screen locked and supports Lock Screen controls. To test: open that screen, tap Play, then lock the device.
The camera is used only in Look up (camera button in the Words tab) to read Korean text from a page; text recognition runs on device and photos are never stored or sent.
Notifications are local only and requested only when the user turns on Daily reminder in Settings. Speech recognition always runs on device; audio is never stored or sent. A Home Screen / Lock Screen widget shows a word of the day. No account is needed. iOS may download Korean speech and translation language packs from Apple.
```

### Trạng thái kiểm thử
- 126 unit test pass. Archive Release và export IPA thành công; chữ ký app và widget hợp lệ, cùng 1.4 (7).
- SpeechAnalyzer: thử trên macOS với giọng đọc tổng hợp 25 giây, có 12 giây im lặng và một lần đổi định dạng âm thanh, ra đủ chữ.
- Nghe rảnh tay: trên simulator tự chuyển sang từ kế tiếp. Đã xem ảnh chụp các màn mới, trừ lịch sử dịch.
- **Chưa thử trên iPhone thật**, cần làm trước khi nộp:
  - [ ] Ghi âm & dịch: đoạn dài có khoảng nghỉ, cắm/rút tai nghe, cuộc gọi đến; xem và xoá trong lịch sử
  - [ ] Tra câu: chụp trang sách thật, chọn ảnh từ thư viện, bản dịch sau khi tải gói ngôn ngữ
  - [ ] Xếp câu, thống kê, bộ lọc "Hay sai"
  - [ ] Nói theo câu với mic thật
  - [ ] Nghe rảnh tay khi khoá màn hình, nút điều khiển ở màn hình khoá
  - [ ] Thông báo nhắc đến đúng giờ
  - [ ] Widget ở màn hình chính và màn hình khoá
  - [ ] Cập nhật đè lên bản cũ, tiến độ học còn nguyên

### Rủi ro
1. Quyền sử dụng danh sách từ giáo trình Seoul và việc rà soát nội dung biên soạn: vẫn như mục rủi ro của 1.3.
2. Ảnh chụp App Store chưa có các màn mới.

### Các bước phát hành
1. Thử hết danh sách trên iPhone thật. Nếu phải sửa code thì tăng build number ở cả ba target rồi archive lại.
2. Gộp nhánh vào `main` và push, để trang quyền riêng tư mới lên trước khi nộp.
3. Build lại khi cần (`-allowProvisioningUpdates` để Xcode tự lấy profile cho widget):
   ```
   xcodebuild -project HangulStudy.xcodeproj -scheme HangulStudy -destination 'generic/platform=iOS' \
     -configuration Release -archivePath build/HangulStudy-1.4-7.xcarchive archive
   ```
4. Upload:
   ```
   xcodebuild -exportArchive -allowProvisioningUpdates -archivePath build/HangulStudy-1.4-7.xcarchive \
     -exportPath build/upload-1.4 -exportOptionsPlist build/ExportOptionsUpload.plist
   ```
5. App Store Connect: tạo version 1.4 → dán "What's New" → chờ build 7 xử lý xong rồi Add Build → nối ghi chú App Review → Add for Review → Submit.

## 1.3 (build 5) — Giáo trình Seoul + dịch bằng giọng nói

### Nội dung "What's New" cho App Store

**Tiếng Việt**

```
• Dịch bằng giọng nói: giữ nút ghi âm, nói tiếng Hàn và xem bản dịch sang ngôn ngữ của app.
Tab "Từ vựng" nay bám theo giáo trình Seoul 1A–2B:
• Hơn 980 từ vựng chia theo 33 bài, mỗi bài hiện đủ từ theo đúng thứ tự giáo trình, chia thành nhóm 7 từ.
• Thẻ ghi nhớ (flashcard): chạm để lật, vuốt phải là "đã thuộc", vuốt trái là "chưa thuộc".
• Ôn từ: quiz 10 câu chọn nghĩa đúng. Từ làm sai sẽ được nhắc lại sớm hơn; mục "Cần ôn" gom các từ đến hạn ôn.
• Theo dõi tiến độ từng bài (đã thuộc / tổng số) và làm lại các câu sai ngay sau mỗi lượt.
• Ngữ pháp gọn hơn: danh sách theo bài, bấm vào để xem giải thích và ví dụ. Bài tập ngữ pháp chia thành lượt 10 câu.
• Giao diện: rung nhẹ khi trả lời đúng/sai, hỗ trợ VoiceOver tốt hơn, Cài đặt chuyển vào nút bánh răng ở tab Học.
• Sửa lỗi chữ ở ô đang chọn bị mờ ở màn Ghép chữ.
```

**English**

```
• Speech translation: hold to record, speak Korean and see the translation in the app language.
The Words tab now follows the Seoul 1A–2B textbook:
• 980+ vocabulary words across 33 lessons; each lesson lists its full vocabulary in textbook order, in groups of 7.
• Flashcards: tap to flip, swipe right for "got it", swipe left for "not yet".
• Word quiz: 10 multiple-choice questions. Missed words come back sooner, and the "Due" filter gathers words ready for review.
• Per-lesson progress (learned / total) and a "Retry missed" button after each round.
• Tidier grammar: a list by unit, tap to see the explanation and examples. Grammar exercises now come in rounds of 10.
• Polish: haptic feedback on right/wrong answers, better VoiceOver support, Settings moved behind a gear button on the Learn tab.
• Fixed a faded label on the selected chip in the Syllable Builder.
```

### Thay đổi chi tiết

**Nội dung**
- Từ vựng 408 → **986 từ** (thêm 578), nguồn là danh sách từ theo bài Seoul 1A–2B. `lessons.json` giữ 33 bài với thứ tự từ như giáo trình; một từ ở nhiều bài thì hiện ở cả các bài đó.
- Phần web chỉ có chữ Hàn + nghĩa Việt. **Loại từ, câu ví dụ, bản dịch và phiên âm của 578 từ mới được biên soạn / sinh tự động** (phiên âm theo Romanization chuẩn, chưa xử lý hết các quy tắc biến âm hiếm).

**Tab Giáo trình**
- Thanh chọn 2 tầng: Từ vựng | Ngữ pháp, rồi chế độ (Danh sách / Thẻ / Ôn từ, hoặc Bài học / Bài tập).
- Một menu Bộ lọc (bài Seoul, unit) + dòng tóm tắt bộ lọc kèm "đã thuộc/tổng" và thanh tiến độ.
- Flashcard 3D, vuốt để đánh dấu; Ôn từ dùng lại màn bài tập; màn kết quả dùng chung (`ResultView`).
- Ôn theo lịch Leitner cho từ vựng (`ProgressStore.vocab`, khóa là chữ Hàn), tách riêng khỏi tiến độ chữ cái; mục "Cần ôn" gom các từ đến hạn.
- Bài tập ngữ pháp chia lượt 10 câu, có "Làm lại câu sai".
- Ngữ pháp: danh sách tiêu đề gom theo bài, mở trang chi tiết riêng.

**Chung**
- Nhãn accessibility cho nút chỉ có icon; icon loa trang trí được ẩn khỏi VoiceOver.
- Rung (haptic) kèm âm đúng/sai.
- Cài đặt rời thanh tab (còn 5 tab, không còn "Thêm"), mở bằng nút bánh răng ở tab Học.
- Sửa ô đang chọn bị mờ ở màn Ghép chữ (bỏ `mask` làm mờ hai đầu).

### Ảnh hưởng quyền riêng tư & quyền truy cập
- **Không đổi.** Không thêm quyền mới, không có mạng, không tài khoản. Dữ liệu mới (`learnedVocab`, `vocabProgress`) chỉ nằm trong `UserDefaults` trên máy, nằm trong phạm vi `PrivacyInfo.xcprivacy` hiện có (`CA92.1`).
- Câu trả lời App Privacy giữ nguyên: **Data Not Collected**.

### Ghi chú gửi App Review (nối thêm vào Notes hiện có)
```
Version 1.3 adds hold-to-record speech translation (existing, on-device recording) and a Seoul 1A–2B vocabulary course to the existing Words tab (flashcards, quiz, spaced-repetition review). All content is bundled in the app; it works offline, needs no account and makes no network requests. Progress is stored locally on the device only. No change to permissions or to the App Privacy answers.
```

### Trạng thái kiểm thử
- 108 unit test (Swift Testing) pass, gồm test mới cho: mỗi bài khớp 100% danh sách từ của giáo trình, quiz luôn có 4 đáp án khác nhau chứa đáp án đúng, lịch ôn từ vựng (`isReviewDue`, kho tiến độ tách riêng).
- Xác nhận bằng ảnh chụp trên simulator (iPhone 17 Pro): thanh 5 tab, nút bánh răng, thanh chọn 2 tầng, dòng tiến độ 0/986, danh sách từ hiển thị đúng.
- **Chưa kiểm tra bằng mắt trên thiết bị / simulator:** vuốt và lật flashcard, menu Bộ lọc, quiz và màn kết quả, trang chi tiết ngữ pháp, nút bánh răng mở Cài đặt, haptic. Cần test tay trước khi nộp.

### Rủi ro / việc cần làm trước khi nộp
1. **Quyền sử dụng nội dung.** Danh sách từ theo giáo trình Seoul lấy từ trang web đã có (`seoultuvung.netlify.app`). Cần chắc chắn có quyền dùng/phân phối nội dung này trong app thương mại (Guideline 5.2, sở hữu trí tuệ).
2. **Rà soát nội dung biên soạn.** Loại từ, câu ví dụ, bản dịch, phiên âm của 578 từ mới chưa có người ngoài duyệt; nên nhờ người biết tiếng Hàn xem một lượt.
3. **Ngữ pháp chưa gắn với bài Seoul.** 70 điểm ngữ pháp chỉ có unit 1–8 (30 điểm chưa có unit); chọn một bài Seoul ở bộ lọc không lọc được ngữ pháp. Cần mục lục giáo trình để làm tiếp.
4. **Thanh chọn / bố cục** ở iPhone màn nhỏ và cỡ chữ lớn (Dynamic Type) chưa được kiểm tra; các tab cũ (ô chữ cái cố định 76pt, viết tay) chưa rà ở cỡ chữ lớn.
5. Thanh tìm kiếm của danh sách từ nằm trên hai thanh chọn nên danh sách bắt đầu khá thấp; xem có cần thu gọn không.

### Các bước phát hành
1. Version trong `project.pbxproj` đã là `MARKETING_VERSION = 1.3`, `CURRENT_PROJECT_VERSION = 5` (mỗi giá trị 4 lần: Debug/Release × hai target). Nếu build 5 đã bị dùng, tăng lên số lớn hơn.
2. Chạy toàn bộ test, rồi archive Release:
   ```
   xcodebuild -project HangulStudy.xcodeproj -scheme HangulStudy -destination 'generic/platform=iOS' \
     -configuration Release -archivePath build/HangulStudy.xcarchive archive
   ```
3. Upload thẳng từ dòng lệnh (`ExportOptions` với `method=app-store-connect`, `destination=upload`, `signingStyle=automatic`, `teamID=<TEAM_ID>`; thư mục `build/` đã nằm trong `.gitignore`):
   ```
   xcodebuild -exportArchive -archivePath build/HangulStudy.xcarchive \
     -exportPath build/upload -exportOptionsPlist build/ExportOptionsUpload.plist
   ```
4. App Store Connect: tạo/chọn version 1.3 → dán "What's New" ở trên → chờ build 5 xử lý xong rồi "Add Build" → nối ghi chú vào App Review Notes → Add for Review → Submit.
5. Sau khi được duyệt: cập nhật mục "Sau khi được duyệt" trong `docs/APP_STORE_CHECKLIST.md` nếu có thay đổi quy trình.

---

## Lịch sử phiên bản

Lấy từ lịch sử git (commit "Bump version").

| Phiên bản | Build | Nội dung chính |
|---|---|---|
| 1.0 | 1 | Bản đầu: bảng chữ cái Hangul, ghép âm tiết, quiz nhiều chế độ có âm đúng/sai, theo dõi tiến độ (Leitner), thứ tự nét và luyện viết, onboarding, hai ngôn ngữ VI/EN |
| 1.1 | 2 | Chấm điểm chữ viết tay, quy tắc phát âm, số đếm, chế độ quiz gõ đáp án |
| 1.2 | 3 | Mẹo phát âm và chấm điểm phát âm (nhận dạng giọng nói trên thiết bị) |
| 1.3 | 4–5 | Dịch bằng giọng nói (giữ để ghi âm, Hàn → ngôn ngữ của app); build 5 thêm giáo trình Seoul: 986 từ theo bài, flashcard, ôn theo lịch, quiz từ vựng, ngữ pháp gọn hơn, nâng cấp giao diện *(đang chuẩn bị)* |
| 1.4 | 6–7 | Ôn tập hôm nay, chuỗi ngày và nhắc học, nói theo câu, nghe chép, nghe rảnh tay, lịch sử dịch, widget; build 7 thêm tra câu bằng ảnh, xếp câu, thống kê; ghi âm đoạn dài ổn định hơn *(đang chuẩn bị)* |
