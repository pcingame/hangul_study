import Foundation

/// Tìm từ vựng và điểm ngữ pháp của giáo trình trong một đoạn tiếng Hàn bất kỳ, kể cả khi danh từ
/// có trợ từ (학교에서) hay động từ đã chia (먹었어요 → 먹다). Dựa trên quy tắc, không dùng ML.
///
/// So khớp trên dạng phân rã NFD (âm tiết tách thành jamo) vì đuôi câu thường dính vào âm tiết
/// cuối của gốc từ: 가 + ㄹ게요 = 갈게요.
// ponytail: chỉ nhận từ có trong giáo trình; từ đồng dạng (사는 = 사다/살다) trả về mọi khả năng.
enum KoreanLookup {
    struct Result {
        var words: [Vocab] = []
        var grammar: [GrammarPoint] = []
    }

    static func lookup(_ text: String) -> Result {
        let tokens = text.precomposedStringWithCanonicalMapping
            .split { $0.isWhitespace || $0.isPunctuation || $0.isSymbol }.map { nfd(String($0)) }
        var words: [Vocab] = []
        var grammarIDs = Set<Int>()
        var index = 0
        while index < tokens.count {
            // Cụm nhiều tiếng ("목이 아프다") được ưu tiên hơn từng từ riêng.
            var step = 1
            for length in self.index.keys.sorted(by: >) where index + length <= tokens.count {
                let window = Array(tokens[index..<(index + length)])
                var found = matches(window, in: self.index[length]?[indexKey(tokens[index + length - 1])] ?? [])
                if length == 1, !isNearNumber(index, in: tokens) { found.removeAll { digits.contains($0.0.word) } }
                guard !found.isEmpty else { continue }
                for (vocab, ending) in found {
                    if !words.contains(where: { $0.id == vocab.id }) { words.append(vocab) }
                    if let ending { grammarIDs.formUnion(particleGrammar(ending)) }
                }
                step = length
                break
            }
            index += step
        }
        let sentence = nfd(text)
        for (id, pattern) in grammarPatterns where matches(pattern, sentence) { grammarIDs.insert(id) }
        // Điểm ngữ pháp học sau thường cụ thể hơn, nên xếp trước các trợ từ cơ bản.
        return Result(words: words, grammar: StudyContent.grammar.filter { grammarIDs.contains($0.id) }.sorted { $0.id > $1.id })
    }

    // MARK: Số một âm tiết

    /// 이, 일, 사, 오… thường không phải là số (이 사진 = ảnh này, 일이 많다 = nhiều việc), nên chỉ
    /// coi là số khi đứng cạnh một số khác hoặc đơn vị đếm.
    private static let digits: Set<String> = ["일", "이", "삼", "사", "오", "육", "칠", "팔", "구"]
    private static let numberContext = Set((digits + ["십", "백", "천", "만", "영", "공", "월", "분", "초", "년", "원", "층", "번", "호", "과", "인분", "개월", "주일", "학년"]).map(nfd))

    private static func isNearNumber(_ position: Int, in tokens: [String]) -> Bool {
        func isNumeric(_ index: Int) -> Bool {
            guard tokens.indices.contains(index) else { return false }
            let token = tokens[index]
            return numberContext.contains(token) || token.unicodeScalars.contains { ("0"..."9").contains($0) }
                || numberContext.contains { unit in suffix(of: token, after: unit).map { !$0.isEmpty && matches(nounEnding, $0) } ?? false }
        }
        return isNumeric(position - 1) || isNumeric(position + 1)
    }

    // MARK: Từ vựng

    private struct Entry {
        let vocab: Vocab
        /// Các tiếng đứng trước tiếng cuối, phải khớp y nguyên.
        let head: [String]
        let last: String
        /// Dạng của tiếng cuối: phần đầu cố định + đuôi được phép theo sau.
        let forms: [(prefix: String, ending: NSRegularExpression)]
        let isNoun: Bool
    }

    /// Chỉ mục: số tiếng → hai jamo đầu của tiếng cuối → các mục, để không phải duyệt hết từ vựng.
    private static let index: [Int: [String: [Entry]]] = StudyContent.vocabulary.map(makeEntry).reduce(into: [:]) { index, entry in
        for key in Set(entry.forms.map { indexKey($0.prefix) }) { index[entry.head.count + 1, default: [:]][key, default: []].append(entry) }
    }

    private static func indexKey(_ text: String) -> String { String(text.unicodeScalars.prefix(2)) }

    private static func makeEntry(_ vocab: Vocab) -> Entry {
        let parts = vocab.word.split { $0.isWhitespace || $0.isPunctuation }.map(String.init)
        let last = parts.last ?? vocab.word
        let isVerb = ["động từ", "tính từ"].contains(vocab.partOfSpeech) && last.hasSuffix("다") && last.count > 1
        var forms: [(prefix: String, ending: NSRegularExpression)]
        if isVerb, last.hasSuffix("이다") {
            forms = [(nfd(String(last.dropLast(2))), nounEnding)] // 감동적이다 → 감동적 + 인/이에요…
        } else if isVerb {
            forms = verbForms(stem: String(last.dropLast()))
        } else {
            forms = [(nfd(last), nounEnding)]
            // 숙제 → 숙제해요, 숙제했어요
            if last.count > 1 { forms += verbForms(stem: last + "하") }
        }
        return Entry(vocab: vocab, head: parts.dropLast().map(nfd), last: nfd(last), forms: forms, isNoun: !isVerb)
    }

    /// Các mục khớp dài nhất; `ending` là phần đuôi sau danh từ (nil với động từ).
    private static func matches(_ window: [String], in entries: [Entry]) -> [(Vocab, String?)] {
        guard let token = window.last else { return [] }
        let head = Array(window.dropLast())
        var best: [(Vocab, String?)] = [], bestLength = 0
        for entry in entries where entry.head == head {
            if entry.last == token { return [(entry.vocab, nil)] }
            for (position, form) in entry.forms.enumerated() {
                guard let rest = suffix(of: token, after: form.prefix), matches(form.ending, rest) else { continue }
                let length = form.prefix.unicodeScalars.count
                if length > bestLength { best = []; bestLength = length }
                if length == bestLength { best.append((entry.vocab, entry.isNoun && position == 0 ? rest : nil)) }
                break
            }
        }
        return best
    }

    /// Gốc động từ/tính từ kèm các biến thể khi chia, gồm cả bất quy tắc ㅂ, ㄷ, ㅅ, 르, ㅡ, ㄹ.
    private static func verbForms(stem: String) -> [(prefix: String, ending: NSRegularExpression)] {
        let full = nfd(stem)
        var scalars = Array(full.unicodeScalars)
        var forms = [(prefix: full, ending: plainEnding)]
        func string(_ s: [Unicode.Scalar]) -> String { String(String.UnicodeScalarView(s)) }
        guard let final = scalars.last else { return forms }
        scalars.removeLast()
        let base = string(scalars)

        if (0x11A8...0x11C2).contains(final.value) { // có patchim
            forms += [(full, euEnding), (full + nfd("아"), aeoEnding), (full + nfd("어"), aeoEnding)]
            switch final {
            case "\u{11B8}": // ㅂ: 덥다 → 더워요, 더우니까; 돕다 → 도와요
                forms += [(base + nfd("우"), vowelEnding), (base + nfd("워"), aeoEnding), (base + nfd("와"), aeoEnding)]
            case "\u{11AE}": // ㄷ: 듣다 → 들어요
                let changed = base + "\u{11AF}"
                forms += [(changed, euEnding), (changed + nfd("아"), aeoEnding), (changed + nfd("어"), aeoEnding)]
            case "\u{11BA}": // ㅅ: 낫다 → 나아요
                forms += [(base, euEnding), (base + nfd("아"), aeoEnding), (base + nfd("어"), aeoEnding)]
            case "\u{11AF}": // ㄹ: 살다 → 사는, 삽니다, 살면
                forms += [(base, droppedRieulEnding), (full, vowelEnding), (full, bareEnding)]
            default: break
            }
            return forms
        }

        forms.append((full, vowelEnding))
        switch final {
        case "\u{1161}" where stem.hasSuffix("하"): forms.append((base + "\u{1162}", aeoEnding)) // 하 → 해
        case "\u{1161}", "\u{1165}", "\u{1162}", "\u{1166}", "\u{1167}": forms.append((full, aeoEnding)) // 가, 서, 보내, 세, 켜
        case "\u{1169}": forms.append((base + "\u{116A}", aeoEnding)) // ㅗ → ㅘ
        case "\u{116E}": forms.append((base + "\u{116F}", aeoEnding)) // ㅜ → ㅝ
        case "\u{1175}": forms.append((base + "\u{1167}", aeoEnding)) // ㅣ → ㅕ
        case "\u{116C}": forms.append((base + "\u{116B}", aeoEnding)) // ㅚ → ㅙ
        case "\u{1173}": // ㅡ: 바쁘 → 바빠, 쓰 → 써; 르: 모르 → 몰라
            forms += [(base + "\u{1161}", aeoEnding), (base + "\u{1165}", aeoEnding)]
            if stem.hasSuffix("르"), scalars.count > 1 {
                let previous = string(Array(scalars.dropLast())) + "\u{11AF}"
                forms += [(previous + nfd("라"), aeoEnding), (previous + nfd("러"), aeoEnding)]
            }
        default: break
        }
        forms.append((full + nfd("어"), aeoEnding)) // 쉬어요, 주어서
        return forms
    }

    // MARK: Đuôi (viết bằng âm tiết thường, được phân rã khi biên dịch; patchim dính liền viết bằng \u)

    private static let n = "\u{11AB}", l = "\u{11AF}", m = "\u{11B7}", b = "\u{11B8}", ss = "\u{11BB}"
    private static let honorific = "세|셔|셨|시(는|고|지|면|네|\(n)|\(l)|\(b))|십"

    private static let nounEnding = regex("^(들)?((에게서|한테서|에서|에게|한테|께서|께|까지|부터|처럼|보다|마다|으로|로|하고|이랑|랑|와|과|에|의|만)?(은|는|이|가|을|를|도|만|요|이나|나|부터|까지|의)?|이에요|예요|이예요|에요|이다|이\(b)니(다|까).*|\(b)니(다|까)|이었.*|였.*|이고|이\(n)(데.*)?|이야|야|이라.*|이\(l).*|이지.*|이면|이네요)$")
    /// Đuôi gắn thẳng vào gốc, không đổi gốc: 먹고, 먹지, 먹는, 먹습니다…
    private static let plainEnding = regex("^(고|지|는|네|게|기|거나|던|자|습|다|도록|잖|나요|죠|겠).*")
    /// Đuôi sau gốc không có patchim: 갈게요, 가면, 갑니다, 가세요…
    private static let vowelEnding = regex("^(\(n)($|데|지|다)|\(l)($|게|까|래|수|지)|\(m)$|\(b)(니|시)|면|니까|니$|러$|려고|려면|며|\(honorific)).*")
    /// Đuôi sau gốc có patchim: 먹으면, 먹은, 먹을까요…
    private static let euEnding = regex("^(으(면|니|러|려|며|\(honorific))|은($|데|지)|을($|게|까|래|수|지)|읍시|음$).*")
    /// Sau dạng 아/어: 먹어요, 먹었어요, 먹어서, 먹어야…
    private static let aeoEnding = regex("^($|요|서|야|도|라|\(ss)|주|줘|줬|드|보|봐|봤|지|졌|져).*")
    private static let droppedRieulEnding = regex("^(는|네|니|\(n)($|데|지)|\(b)(니|시)|\(honorific)).*")
    private static let bareEnding = regex("^(게요|까요|래요)?$") // 살 거예요, 살게요

    // MARK: Ngữ pháp

    private static func particleGrammar(_ ending: String) -> [Int] {
        particlePatterns.filter { matches($0.1, ending) }.map(\.0)
    }

    /// Trợ từ chỉ xét sau một danh từ đã nhận ra, vì 이/가/은/는 cũng xuất hiện giữa các từ khác.
    private static let particlePatterns: [(Int, NSRegularExpression)] = [
        (1, "(은|는)$"), (2, "^(들)?(이|가)$"), (3, "(을|를)$"), (4, "^(이에요|예요)$"), (5, "도$"), (6, "^에(는|도)?$"),
        (7, "^에서"), (8, "^(와|과|이랑|랑|하고)"), (17, "^(에게|한테)"), (18, "(부터|까지)"), (19, "^(으로|로)"),
        (20, "의$"), (21, "^보다"), (22, "만"), (53, "^(이)?\(b)니(다|까)")
    ].map { ($0.0, regex($0.1)) }

    private static let aeoVowel = "[\u{1161}\u{1165}\u{1167}\u{116A}\u{116F}\u{1162}\u{116B}]"

    /// Khóa là `GrammarPoint.id`. Các mục theo chủ đề (giờ giấc, chào hỏi, ngữ điệu…) không có mẫu.
    static let grammarPatterns: [Int: NSRegularExpression] = [
        9: "(?<!\(ss)ᄋ)\(aeoVowel)요", 10: "(?<!이)\(b)니(다|까)|습니(다|까)", 11: "(^|\\s)안 ", 12: "고 싶",
        13: "(?<!주)(?<!마)(?<!안녕하)세요", 14: "(?<!이)(?<!게)\(ss)(어|습|다|는데|지)", 15: "\(l) (거(예|에)|겁)",
        16: "(?<!그리)(?<!려)고 (?!싶|있)", 23: "(이|가) 아니(에|예)", 24: "(이|가) (있|없)", 25: "지 않", 26: "(^|\\s)못 |지 못",
        27: "\(b)시다", 28: "\(l)까요", 29: "\(l) 수 (있|없)", 30: "지 (마|말)", 31: "(?<!하나)\(aeoVowel) 주(세|시|실)",
        32: "\(aeoVowel)(?<!그래)(?<!혼자)서(\\s|,|$)", 33: "니까(\\s|,|요|$)(?!\\?)", 34: "지만", 35: "면(\\s|,|$)", 36: "러 (\\S+ )?(가|오|와|왔|갔|갈|올)",
        37: "고 (있|계)", 38: "\(aeoVowel) (보(세|\(l)|고|니|았)|봐|봤)", 39: "야 (해|하|돼|되|했|됐)", 40: "\(aeoVowel)도 (돼|되|괜찮)",
        41: "면 안 (돼|되)", 42: "\(l)게요", 44: "기 전에|\(n) 후에", 45: "\(l) 때", 54: "(이|가) 아닙니", 70: "네요"
    ].mapValues(regex)

    // MARK: Tiện ích

    private static func nfd(_ text: String) -> String { text.decomposedStringWithCanonicalMapping }

    private static func regex(_ pattern: String) -> NSRegularExpression {
        // Mẫu là hằng số trong mã nguồn, có test chạy qua tất cả.
        try! NSRegularExpression(pattern: nfd(pattern))
    }

    private static func matches(_ regex: NSRegularExpression, _ text: String) -> Bool {
        regex.firstMatch(in: text, range: NSRange(location: 0, length: text.utf16.count)) != nil
    }

    /// So theo scalar, vì `hasPrefix` của String so theo ký tự ghép nên 가 không phải tiền tố của 갈.
    private static func suffix(of text: String, after prefix: String) -> String? {
        let text = text.unicodeScalars, prefix = prefix.unicodeScalars
        guard text.starts(with: prefix) else { return nil }
        return String(text.dropFirst(prefix.count))
    }
}
