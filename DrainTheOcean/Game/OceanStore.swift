import Foundation

struct OceanStore {
    private let defaults: UserDefaults
    private let key = "ocean.beach.v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func restore() -> OceanGame {
        guard let data = defaults.data(forKey: key),
              let saved = try? JSONDecoder().decode(OceanGame.self, from: data) else {
            return OceanGame()
        }
        return saved
    }

    func save(_ game: OceanGame) {
        do {
            defaults.set(try JSONEncoder().encode(game), forKey: key)
        } catch {
            assertionFailure("Speichern fehlgeschlagen: \(error)")
        }
    }
}
