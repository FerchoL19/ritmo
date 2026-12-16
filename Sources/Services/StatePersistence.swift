import Foundation

struct StatePersistence {
    private let url: URL = {
        let folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(StorageKeys.appFolder, isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appendingPathComponent(StorageKeys.stateFile)
    }()

    func load() -> SavedState {
        guard let data = try? Data(contentsOf: url) else { return SavedState() }
        do {
            return try JSONDecoder().decode(SavedState.self, from: data)
        } catch {
            NSLog("Ritmo: no pude leer el estado guardado: \(error)")
            return SavedState()
        }
    }

    func save(_ state: SavedState) {
        do {
            try JSONEncoder().encode(state).write(to: url, options: .atomic)
        } catch {
            NSLog("Ritmo: no pude guardar el estado: \(error)")
        }
    }
}
