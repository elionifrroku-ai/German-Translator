import Foundation

public struct PersistenceStore: Sendable {
    public let directory: URL
    private let fileName: String
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    public init(directory: URL, fileName: String = "german-translator-state.json") {
        self.directory = directory
        self.fileName = fileName
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        self.encoder = encoder
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        self.decoder = decoder
    }

    public var fileURL: URL {
        directory.appendingPathComponent(fileName)
    }

    public func load() throws -> AppSnapshot {
        let url = fileURL
        guard FileManager.default.fileExists(atPath: url.path) else {
            return AppSnapshot()
        }
        let data = try Data(contentsOf: url)
        return try decoder.decode(AppSnapshot.self, from: data)
    }

    public func save(_ snapshot: AppSnapshot) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let data = try encoder.encode(snapshot)
        try data.write(to: fileURL, options: [.atomic])
    }

    public func saveImportedFile(named name: String, data: Data) throws -> URL {
        let folder = directory.appendingPathComponent("Imports", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let safe = name.replacingOccurrences(of: "/", with: "-")
        let url = folder.appendingPathComponent(safe)
        try data.write(to: url, options: [.atomic])
        return url
    }

    public func importedFileURL(named name: String) -> URL {
        directory.appendingPathComponent("Imports", isDirectory: true).appendingPathComponent(name)
    }
}

public struct AppLibrary: Sendable {
    public var snapshot: AppSnapshot
    private let bundled: Lesson

    public init(snapshot: AppSnapshot, bundledLesson: Lesson) {
        var snapshot = snapshot
        if !snapshot.lessons.contains(where: { $0.isBundled }) {
            snapshot.lessons.insert(bundledLesson, at: 0)
        }
        self.snapshot = snapshot
        self.bundled = bundledLesson
    }

    public mutating func upsert(lesson: Lesson) {
        if let index = snapshot.lessons.firstIndex(where: { $0.id == lesson.id }) {
            snapshot.lessons[index] = lesson
        } else {
            snapshot.lessons.insert(lesson, at: snapshot.lessons.firstIndex(where: { !$0.isBundled }) ?? snapshot.lessons.count)
        }
    }

    public mutating func save(link: SavedVideoLink) {
        snapshot.links.removeAll { $0.urlString == link.urlString }
        snapshot.links.insert(link, at: 0)
    }

    public mutating func save(session: SessionState) {
        snapshot.sessions[session.lessonId] = session
    }

    public mutating func save(plan: DailyPlan) {
        snapshot.plans[plan.dateKey] = plan
    }

    public mutating func recordMissed(german: String, albanian: String) {
        if let index = snapshot.missedPhrases.firstIndex(where: { $0.german.caseInsensitiveCompare(german) == .orderedSame }) {
            snapshot.missedPhrases[index].timesMissed += 1
            snapshot.missedPhrases[index].lastMissedAt = Date()
        } else {
            snapshot.missedPhrases.insert(MissedPhrase(german: german, albanian: albanian), at: 0)
        }
    }

    public func session(for lessonId: String) -> SessionState? {
        snapshot.sessions[lessonId]
    }
}
