import Foundation

/// Marketing version and build number shown in the Albanian UI so a tester can identify the binary.
public enum AppVersion {
    public static func read(from bundle: Bundle = .main) -> (version: String, build: String) {
        (string(bundle, "CFBundleShortVersionString"), string(bundle, "CFBundleVersion"))
    }

    public static func albanianLine(version: String, build: String) -> String {
        "Versioni \(version) · Ndërtimi \(build)"
    }

    public static func albanianLine(from bundle: Bundle = .main) -> String {
        let info = read(from: bundle)
        return albanianLine(version: info.version, build: info.build)
    }

    private static func string(_ bundle: Bundle, _ key: String) -> String {
        guard let value = bundle.object(forInfoDictionaryKey: key) as? String else { return "—" }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "—" : trimmed
    }
}
