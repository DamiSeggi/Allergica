import Foundation
import OSLog

/// Keeps a copy of the user's data on the device, so the app can show it without a connection.
/// Writing is best effort: if a copy can't be saved, the app works as before and only loses the offline view.
nonisolated struct OfflineCache: Sendable {
    static let shared = OfflineCache(directory: URL.applicationSupportDirectory.appending(path: "OfflineCache"))

    private static let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "Allergica",
        category: "offline-cache"
    )

    let directory: URL

    func save(_ value: some Encodable, named name: String) {
        do {
            try prepareDirectory()
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .secondsSince1970
            try encoder.encode(value).write(to: url(for: name), options: .atomic)
        } catch {
            Self.logger.error("Saving \(name) failed: \(error.localizedDescription)")
        }
    }

    /// The saved data, or `nil` if there is none or it can't be read.
    func load<Value: Decodable>(_: Value.Type, named name: String) -> Value? {
        guard let data = try? Data(contentsOf: url(for: name)) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .secondsSince1970
        do {
            return try decoder.decode(Value.self, from: data)
        } catch {
            Self.logger.error("Reading \(name) failed: \(error.localizedDescription)")
            return nil
        }
    }

    func contains(_ name: String) -> Bool {
        FileManager.default.fileExists(atPath: url(for: name).path)
    }

    func remove(_ name: String) {
        try? FileManager.default.removeItem(at: url(for: name))
    }

    /// Removes every saved copy, e.g. when the account or session is replaced.
    func removeAll() {
        try? FileManager.default.removeItem(at: directory)
    }

    /// Creates the directory on first use. The copy can be downloaded again, so it is kept out of device backups.
    private func prepareDirectory() throws {
        guard !FileManager.default.fileExists(atPath: directory.path) else { return }
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        var excludedDirectory = directory
        try excludedDirectory.setResourceValues(values)
    }

    private func url(for name: String) -> URL {
        directory.appending(path: "\(name).json")
    }
}
