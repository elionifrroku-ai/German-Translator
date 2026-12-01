import Foundation

public struct ParsedVideoURL: Hashable, Sendable {
    public var original: String
    public var provider: VideoProvider
    public var videoID: String?
    public var startSeconds: TimeInterval
    public var playbackURL: String
    public var embedURL: String?
    public var searchURL: String?

    public init(
        original: String,
        provider: VideoProvider,
        videoID: String? = nil,
        startSeconds: TimeInterval = 0,
        playbackURL: String,
        embedURL: String? = nil,
        searchURL: String? = nil
    ) {
        self.original = original
        self.provider = provider
        self.videoID = videoID
        self.startSeconds = startSeconds
        self.playbackURL = playbackURL
        self.embedURL = embedURL
        self.searchURL = searchURL
    }
}

public struct VideoDiscoveryQuery: Hashable, Sendable {
    public var topic: String
    public var youtubeURL: String
    public var googleVideosURL: String

    public init(topic: String) {
        self.topic = topic
        let encoded = topic.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? topic
        self.youtubeURL = "https://www.youtube.com/results?search_query=deutsch+\(encoded)"
        self.googleVideosURL = "https://www.google.com/search?tbm=vid&q=deutsch+\(encoded)"
    }
}

public struct VideoURLParser: Sendable {
    public init() {}

    public func parse(_ raw: String) -> ParsedVideoURL? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URL(string: trimmed), url.scheme == "http" || url.scheme == "https" else {
            return nil
        }
        let host = (url.host ?? "").lowercased()
        if host.contains("youtube.com") || host.contains("youtu.be") {
            return parseYouTube(url, original: trimmed)
        }
        if host.contains("vimeo.com") {
            return parseVimeo(url, original: trimmed)
        }
        let start = extractGenericStart(url)
        return ParsedVideoURL(
            original: trimmed,
            provider: host.contains("google.") ? .googleVideos : .other,
            startSeconds: start,
            playbackURL: trimmed
        )
    }

    public func playbackURL(for link: SavedVideoLink) -> URL? {
        if let parsed = parse(link.urlString) {
            if let embed = parsed.embedURL, let url = URL(string: embed) {
                return url
            }
            return URL(string: parsed.playbackURL)
        }
        return URL(string: link.urlString)
    }

    public func timestampedYouTubeEmbed(videoID: String, start: TimeInterval) -> String {
        "https://www.youtube-nocookie.com/embed/\(videoID)?start=\(Int(start))&rel=0"
    }

    private func parseYouTube(_ url: URL, original: String) -> ParsedVideoURL {
        var videoID: String?
        if (url.host ?? "").contains("youtu.be") {
            videoID = url.path.split(separator: "/").first.map(String.init)
        } else if let query = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems {
            videoID = query.first(where: { $0.name == "v" })?.value
        }
        if videoID == nil {
            let parts = url.path.split(separator: "/")
            if let index = parts.firstIndex(of: "embed"), parts.indices.contains(index + 1) {
                videoID = String(parts[index + 1])
            }
            if let index = parts.firstIndex(of: "shorts"), parts.indices.contains(index + 1) {
                videoID = String(parts[index + 1])
            }
        }
        let start = extractYouTubeStart(url)
        let playback = original
        let embed = videoID.map { timestampedYouTubeEmbed(videoID: $0, start: start) }
        return ParsedVideoURL(
            original: original,
            provider: .youtube,
            videoID: videoID,
            startSeconds: start,
            playbackURL: playback,
            embedURL: embed
        )
    }

    private func parseVimeo(_ url: URL, original: String) -> ParsedVideoURL {
        let id = url.path.split(separator: "/").last.map(String.init)
        let start = extractGenericStart(url)
        var embed: String?
        if let id {
            embed = "https://player.vimeo.com/video/\(id)#t=\(Int(start))s"
        }
        return ParsedVideoURL(
            original: original,
            provider: .vimeo,
            videoID: id,
            startSeconds: start,
            playbackURL: original,
            embedURL: embed
        )
    }

    private func extractYouTubeStart(_ url: URL) -> TimeInterval {
        let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        let items = components?.queryItems ?? []
        if let t = items.first(where: { $0.name == "t" || $0.name == "start" })?.value {
            return parseDurationToken(t)
        }
        if let fragment = url.fragment, fragment.hasPrefix("t=") {
            return parseDurationToken(String(fragment.dropFirst(2)))
        }
        return 0
    }

    private func extractGenericStart(_ url: URL) -> TimeInterval {
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        if let t = items.first(where: { ["t", "start", "time"].contains($0.name) })?.value {
            return parseDurationToken(t)
        }
        if let fragment = url.fragment {
            if fragment.hasPrefix("t=") {
                return parseDurationToken(String(fragment.dropFirst(2)))
            }
        }
        return 0
    }

    public func parseDurationToken(_ token: String) -> TimeInterval {
        let cleaned = token.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if cleaned.allSatisfy({ $0.isNumber || $0 == "." }) {
            return TimeInterval(cleaned) ?? 0
        }
        var hours = 0.0, minutes = 0.0, seconds = 0.0
        var number = ""
        func flush(_ unit: Character?) {
            guard let value = Double(number) else {
                number = ""
                return
            }
            number = ""
            switch unit {
            case "h": hours += value
            case "m": minutes += value
            case "s": seconds += value
            default: seconds += value
            }
        }
        for character in cleaned {
            if character.isNumber || character == "." {
                number.append(character)
            } else {
                flush(character)
            }
        }
        if !number.isEmpty {
            flush(nil)
        }
        return hours * 3600 + minutes * 60 + seconds
    }
}
