import Foundation

public struct CEFREstimate: Hashable, Sendable {
    public var level: CEFRLevel
    public var isEstimate: Bool
    public var vocabularyScore: Double
    public var grammarScore: Double
    public var idiomScore: Double
    public var speedScore: Double?
    public var wordsPerMinute: Double?
    public var rationaleAlbanian: String

    public init(
        level: CEFRLevel,
        isEstimate: Bool = true,
        vocabularyScore: Double,
        grammarScore: Double,
        idiomScore: Double,
        speedScore: Double? = nil,
        wordsPerMinute: Double? = nil,
        rationaleAlbanian: String
    ) {
        self.level = level
        self.isEstimate = isEstimate
        self.vocabularyScore = vocabularyScore
        self.grammarScore = grammarScore
        self.idiomScore = idiomScore
        self.speedScore = speedScore
        self.wordsPerMinute = wordsPerMinute
        self.rationaleAlbanian = rationaleAlbanian
    }
}

public struct CEFREstimator: Sendable {
    private let a1: Set<String>
    private let a2: Set<String>
    private let idioms: [String]

    public init() {
        a1 = Self.a1Words
        a2 = Self.a2Words
        idioms = Self.idiomPhrases
    }

    public func estimate(text: String, time: TimeRange? = nil) -> CEFREstimate {
        let tokens = tokenize(text)
        let vocabulary = vocabularyScore(tokens)
        let grammar = grammarScore(text)
        let idiom = idiomScore(text)
        var speed: Double?
        var wpm: Double?
        if let duration = time?.duration, duration > 0 {
            wpm = (Double(tokens.count) / duration) * 60
            if let spoken = wpm {
                if spoken < 90 { speed = 0.15 }
                else if spoken < 120 { speed = 0.35 }
                else if spoken < 150 { speed = 0.55 }
                else if spoken < 180 { speed = 0.75 }
                else { speed = 0.9 }
            }
        }

        var combined = vocabulary * 0.4 + grammar * 0.35 + idiom * 0.15
        if let speed {
            combined += speed * 0.1
        } else {
            combined = vocabulary * 0.45 + grammar * 0.4 + idiom * 0.15
        }
        let level = level(for: combined)
        let rationale = rationale(level: level, vocabulary: vocabulary, grammar: grammar, idiom: idiom, wpm: wpm)
        return CEFREstimate(
            level: level,
            vocabularyScore: vocabulary,
            grammarScore: grammar,
            idiomScore: idiom,
            speedScore: speed,
            wordsPerMinute: wpm,
            rationaleAlbanian: rationale
        )
    }

    public func tokenize(_ text: String) -> [String] {
        let lowered = text.lowercased()
            .replacingOccurrences(of: "ß", with: "ss")
        let scalars = lowered.unicodeScalars.map { CharacterSet.alphanumerics.contains($0) || $0 == "-" ? Character($0) : " " }
        return String(scalars)
            .split(separator: " ")
            .map(String.init)
            .filter { $0.count > 1 }
    }

    private func vocabularyScore(_ tokens: [String]) -> Double {
        guard !tokens.isEmpty else { return 0 }
        var unknown = 0
        var a2Count = 0
        for token in tokens {
            if a1.contains(token) { continue }
            if a2.contains(token) { a2Count += 1; continue }
            unknown += 1
        }
        let unknownRatio = Double(unknown) / Double(tokens.count)
        let a2Ratio = Double(a2Count) / Double(tokens.count)
        return min(1, unknownRatio * 1.3 + a2Ratio * 0.45)
    }

    private func grammarScore(_ text: String) -> Double {
        let lower = text.lowercased()
        var score = 0.0
        let subordinate = [" weil ", " dass ", " obwohl ", " wenn ", " damit ", " nachdem ", " bevor ", " während "]
        score += Double(subordinate.filter { lower.contains($0) }.count) * 0.12
        if lower.contains("würde") || lower.contains("hätte") || lower.contains("wäre") || lower.contains("könnte") {
            score += 0.22
        }
        if lower.range(of: #"\b(wird|werden|wurde|worden)\b"#, options: .regularExpression) != nil {
            score += 0.16
        }
        if lower.contains(" nicht nur ") || lower.contains(" sowohl ") || lower.contains(" je ") {
            score += 0.12
        }
        let relative = [" der ", " die ", " das ", " den ", " dem ", " dessen ", " deren "]
        if relative.contains(where: { lower.contains($0) }) && lower.contains(",") {
            score += 0.08
        }
        return min(1, score)
    }

    private func idiomScore(_ text: String) -> Double {
        let lower = text.lowercased()
        let hits = idioms.filter { lower.contains($0) }.count
        return min(1, Double(hits) * 0.28)
    }

    private func level(for score: Double) -> CEFRLevel {
        switch score {
        case ..<0.18: return .a1
        case ..<0.34: return .a2
        case ..<0.52: return .b1
        case ..<0.7: return .b2
        case ..<0.85: return .c1
        default: return .c2
        }
    }

    private func rationale(level: CEFRLevel, vocabulary: Double, grammar: Double, idiom: Double, wpm: Double?) -> String {
        var parts = ["Vlerësim \(level.rawValue) nga fjalori, gramatika"]
        if idiom > 0.2 { parts.append("shprehje idiomatike") }
        if let wpm {
            parts.append(String(format: "shpejtësi e folur %.0f fjalë/min", wpm))
        }
        parts.append("Mund ta ndryshosh nivelin nëse të duket ndryshe.")
        return parts.joined(separator: " · ")
    }

    private static let a1Words: Set<String> = [
        "ich", "du", "er", "sie", "es", "wir", "ihr", "sie", "bin", "bist", "ist", "sind", "seid",
        "haben", "habe", "hat", "und", "oder", "aber", "ja", "nein", "bitte", "danke", "guten",
        "morgen", "tag", "abend", "heute", "morgen", "jetzt", "hier", "da", "gut", "schlecht",
        "gross", "klein", "ein", "eine", "der", "die", "das", "den", "dem", "mir", "dir", "mich",
        "dich", "nicht", "auch", "sehr", "viel", "wenig", "was", "wer", "wo", "wie", "wann",
        "warum", "gehen", "kommen", "machen", "sehen", "hoeren", "sprechen", "essen", "trinken",
        "kaufen", "wohnen", "arbeiten", "lernen", "deutsch", "brot", "wasser", "kaffee", "tee",
        "haus", "wohnung", "stadt", "name", "freund", "familie", "zeit", "tag", "woche", "jahr",
        "euro", "zwei", "drei", "vier", "fuenf", "sechs", "sieben", "acht", "neun", "zehn",
        "hallo", "tschuss", "bitte", "danke", "gut", "heute", "morgen"
    ]

    private static let a2Words: Set<String> = [
        "deshalb", "danach", "zuerst", "spaeter", "manchmal", "oft", "selten", "immer", "nie",
        "broetchen", "kuchen", "arbeit", "park", "wetter", "nachbarin", "alltag", "plan",
        "spaziergang", "stueck", "hunger", "bar", "kosten", "frage", "nachmittag", "gestern",
        "morgen", "frueh", "spaet", "freundlich", "kurz", "lange", "besser", "mehr", "helfen",
        "wiederholen", "ueben", "sich", "fuehlen", "sicher", "kommen", "aus", "albanien"
    ]

    private static let idiomPhrases: [String] = [
        "klingt nach", "im alltag", "zum mitnehmen", "viel erfolg", "bis bald",
        "den ganzen tag", "eine gute idee", "frisch aus dem ofen", "sich sicher fühlen",
        "sich sicher fuehlen", "mehr als", "auf keinen fall", "in der tat"
    ]
}
