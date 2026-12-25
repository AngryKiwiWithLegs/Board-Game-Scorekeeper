import Foundation
import Observation

/// All games on this device. Every change is written to disk straight away.
@Observable
final class GameStore {
    private struct File: Codable {
        var version = 1
        var games: [Game]
    }

    private(set) var games: [Game] = []
    /// Set when the last write failed, so the app can say so instead of losing a game silently.
    var saveFailed = false

    @ObservationIgnored private let url: URL

    init(url: URL = GameStore.defaultURL) {
        self.url = url
        load()
    }

    static var defaultURL: URL {
        URL.applicationSupportDirectory.appending(path: "games.json")
    }

    var ongoing: [Game] {
        games.filter { !$0.isFinished }.sorted { $0.updatedAt > $1.updatedAt }
    }

    var finished: [Game] {
        games.filter(\.isFinished).sorted { $0.updatedAt > $1.updatedAt }
    }

    func game(_ id: UUID) -> Game? {
        games.first { $0.id == id }
    }

    func add(_ game: Game) {
        games.append(game)
        save()
    }

    func update(_ id: UUID, _ change: (inout Game) -> Void) {
        guard let index = games.firstIndex(where: { $0.id == id }) else { return }
        change(&games[index])
        games[index].updatedAt = .now
        save()
    }

    func delete(_ id: UUID) {
        games.removeAll { $0.id == id }
        save()
    }

    func deleteAll() {
        games = []
        save()
    }

    private func load() {
        guard let data = try? Data(contentsOf: url) else { return }
        do {
            games = try JSONDecoder().decode(File.self, from: data).games
        } catch {
            // Keep an unreadable file aside rather than overwrite it with an empty one.
            let backup = url.deletingPathExtension().appendingPathExtension("unreadable-\(UUID().uuidString).json")
            try? FileManager.default.moveItem(at: url, to: backup)
        }
    }

    private func save() {
        do {
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(File(games: games)).write(to: url, options: .atomic)
            saveFailed = false
        } catch {
            saveFailed = true
        }
    }
}
