import Foundation

public enum CaptionParserError: Error, Equatable {
    case emptyInput
    case unrecognizedFormat
}

public struct CaptionParser: Sendable {
    public init() {}

    public func parse(text raw: String, source: MediaKind = .captions) throws -> Transcript {
        let text = raw.replacingOccurrences(of: "\r\n", with: "\n").replacingOccurrences(of: "\r", with: "\n")
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw CaptionParserError.emptyInput }

        if trimmed.hasPrefix("WEBVTT") {
            return Transcript(cues: parseWebVTT(trimmed), source: source)
        }
        if looksLikeSRT(trimmed) {
            return Transcript(cues: parseSRT(trimmed), source: source)
        }
        if looksLikeVTT(trimmed) {
            return Transcript(cues: parseWebVTT(trimmed), source: source)
        }
        return Transcript(cues: parsePlainGerman(trimmed), plainText: trimmed, source: .pastedTranscript)
    }

    public func parseFile(named fileName: String, contents: String) throws -> Transcript {
        let lower = fileName.lowercased()
        if lower.hasSuffix(".vtt") {
            return Transcript(cues: parseWebVTT(contents), source: .captions)
        }
        if lower.hasSuffix(".srt") {
            return Transcript(cues: parseSRT(contents), source: .captions)
        }
        return try parse(text: contents)
    }

    private func looksLikeVTT(_ text: String) -> Bool {
        text.hasPrefix("WEBVTT") || text.contains(" --> ") && text.contains(".")
    }

    private func looksLikeSRT(_ text: String) -> Bool {
        text.contains(" --> ") && text.range(of: #"\d{2}:\d{2}:\d{2},"#, options: .regularExpression) != nil
    }

    private func parseWebVTT(_ text: String) -> [CaptionCue] {
        let body = text.replacingOccurrences(of: "WEBVTT", with: "", options: [.anchored])
        return parseTimedBlocks(body, decimalSeparator: ".")
    }

    private func parseSRT(_ text: String) -> [CaptionCue] {
        parseTimedBlocks(text, decimalSeparator: ",")
    }

    private func parseTimedBlocks(_ text: String, decimalSeparator: Character) -> [CaptionCue] {
        let blocks = text.components(separatedBy: "\n\n").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        var cues: [CaptionCue] = []
        for (index, block) in blocks.enumerated() {
            let lines = block.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
            guard let timeLine = lines.first(where: { $0.contains("-->") }) else { continue }
            let timeParts = timeLine.components(separatedBy: "-->").map { $0.trimmingCharacters(in: .whitespaces) }
            guard timeParts.count >= 2 else { continue }
            let start = parseClock(timeParts[0], decimalSeparator: decimalSeparator)
            let endRaw = timeParts[1].split(whereSeparator: { $0 == " " }).first.map(String.init) ?? timeParts[1]
            let end = parseClock(endRaw, decimalSeparator: decimalSeparator)
            let textLines = lines.drop(while: { !$0.contains("-->") }).dropFirst()
                .filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty && Int($0.trimmingCharacters(in: .whitespaces)) == nil }
            let joined = textLines.joined(separator: " ").replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            let parsed = splitSpeaker(joined)
            cues.append(
                CaptionCue(
                    id: "cue-\(index + 1)",
                    time: TimeRange(start: start, end: end),
                    text: parsed.text,
                    speaker: parsed.speaker
                )
            )
        }
        return cues
    }

    private func parsePlainGerman(_ text: String) -> [CaptionCue] {
        let normalized = text.replacingOccurrences(of: "\n", with: " ")
        let pieces = splitSentences(normalized)
        var cursor: TimeInterval = 0
        var cues: [CaptionCue] = []
        for (index, piece) in pieces.enumerated() {
            let duration = estimatedSpokenDuration(piece)
            let parsed = splitSpeaker(piece)
            cues.append(
                CaptionCue(
                    id: "plain-\(index + 1)",
                    time: TimeRange(start: cursor, end: cursor + duration),
                    text: parsed.text,
                    speaker: parsed.speaker
                )
            )
            cursor += duration
        }
        return cues
    }

    public func splitSentences(_ text: String) -> [String] {
        let separators = CharacterSet(charactersIn: ".!?")
        var sentences: [String] = []
        var current = ""
        for character in text {
            current.append(character)
            if String(character).rangeOfCharacter(from: separators) != nil {
                let trimmed = current.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty { sentences.append(trimmed) }
                current = ""
            }
        }
        let trailing = current.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trailing.isEmpty { sentences.append(trailing) }
        return sentences.isEmpty ? [text.trimmingCharacters(in: .whitespacesAndNewlines)] : sentences
    }

    public func splitSpeaker(_ raw: String) -> (speaker: String?, text: String) {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let delimiters = [": ", " - "]
        for delimiter in delimiters {
            if let range = trimmed.range(of: delimiter) {
                let speaker = String(trimmed[..<range.lowerBound]).trimmingCharacters(in: .whitespaces)
                let body = String(trimmed[range.upperBound...]).trimmingCharacters(in: .whitespaces)
                if speaker.count <= 24, speaker.split(separator: " ").count <= 3, !body.isEmpty {
                    return (speaker, body)
                }
            }
        }
        return (nil, trimmed)
    }

    public func estimatedSpokenDuration(_ text: String) -> TimeInterval {
        let words = max(1, text.split(whereSeparator: { $0.isWhitespace }).count)
        return Double(words) / 2.2
    }

    private func parseClock(_ raw: String, decimalSeparator: Character) -> TimeInterval {
        let cleaned = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: String(decimalSeparator), with: ".")
        let parts = cleaned.split(separator: ":").map(String.init)
        guard !parts.isEmpty else { return 0 }
        var values = parts.compactMap { Double($0) }
        while values.count < 3 { values.insert(0, at: 0) }
        if values.count > 3 {
            values = Array(values.suffix(3))
        }
        let hours = values[0]
        let minutes = values[1]
        let seconds = values[2]
        return hours * 3600 + minutes * 60 + seconds
    }
}
