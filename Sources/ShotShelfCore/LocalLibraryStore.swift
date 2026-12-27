import Foundation

public struct LocalLibraryStore: Sendable {
    public let directoryURL: URL

    public init(directoryURL: URL) {
        self.directoryURL = directoryURL
    }

    public var stateURL: URL { directoryURL.appendingPathComponent("library.json") }
    public var cacheURL: URL { directoryURL.appendingPathComponent("analysis-cache.json") }

    public static func defaultDirectoryURL() -> URL {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support", isDirectory: true)
        return support.appendingPathComponent("ShotShelf", isDirectory: true)
    }

    public func loadState() throws -> LibraryState {
        guard FileManager.default.fileExists(atPath: stateURL.path) else {
            return LibraryState()
        }
        let data = try Data(contentsOf: stateURL)
        return try JSONDecoder().decode(LibraryState.self, from: data)
    }

    public func saveState(_ state: LibraryState) throws {
        try ensureDirectory()
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        let data = try encoder.encode(state)
        try data.write(to: stateURL, options: .atomic)
    }

    public func loadCache() throws -> [String: CachedAnalysis] {
        guard FileManager.default.fileExists(atPath: cacheURL.path) else { return [:] }
        let data = try Data(contentsOf: cacheURL)
        return try JSONDecoder().decode([String: CachedAnalysis].self, from: data)
    }

    public func saveCache(_ cache: [String: CachedAnalysis]) throws {
        try ensureDirectory()
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        let data = try encoder.encode(cache)
        try data.write(to: cacheURL, options: .atomic)
    }

    private func ensureDirectory() throws {
        try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
    }
}
