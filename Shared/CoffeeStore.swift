import Foundation

/// Archivo compartido entre la app y el widget (a través del App Group).
enum CoffeeStore {
    /// Los instaladores como Sideloadly o AltStore cambian el nombre del App Group al firmar,
    /// así que se busca el que realmente tiene concedido la app.
    private static let sharedFolder: URL? = {
        var candidates = Bundle.main.object(forInfoDictionaryKey: "ALTAppGroups") as? [String] ?? []
        candidates += provisionedGroups()
        if let configured = Bundle.main.object(forInfoDictionaryKey: "AppGroupID") as? String {
            candidates.append(configured)
        }
        return candidates.lazy
            .compactMap { FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: $0) }
            .first
    }()

    /// `false` si la app y el widget no pueden compartir datos.
    static var isShared: Bool { sharedFolder != nil }

    private static var fileURL: URL {
        let folder = sharedFolder
            ?? FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return folder.appendingPathComponent("cafes.json")
    }

    private static func provisionedGroups() -> [String] {
        guard let url = Bundle.main.url(forResource: "embedded", withExtension: "mobileprovision"),
              let data = try? Data(contentsOf: url),
              let start = data.range(of: Data("<?xml".utf8)),
              let end = data.range(of: Data("</plist>".utf8), in: start.lowerBound..<data.endIndex),
              let plist = try? PropertyListSerialization.propertyList(
                  from: data.subdata(in: start.lowerBound..<end.upperBound), format: nil) as? [String: Any],
              let entitlements = plist["Entitlements"] as? [String: Any]
        else { return [] }
        return entitlements["com.apple.security.application-groups"] as? [String] ?? []
    }

    static func load() -> CoffeeData {
        var result = CoffeeData()
        var coordinationError: NSError?
        NSFileCoordinator().coordinate(readingItemAt: fileURL, error: &coordinationError) { url in
            result = (try? read(url)) ?? CoffeeData()
        }
        return result
    }

    /// Lee, modifica y guarda de forma atómica. Si el archivo existe pero no se puede leer,
    /// lanza un error en vez de sobrescribirlo, para no perder el historial.
    @discardableResult
    static func update(_ change: (inout CoffeeData) -> Void) throws -> CoffeeData {
        var result = CoffeeData()
        var coordinationError: NSError?
        var thrown: Error?
        NSFileCoordinator().coordinate(writingItemAt: fileURL, options: .forMerging, error: &coordinationError) { url in
            do {
                var data = try read(url)
                change(&data)
                try JSONEncoder().encode(data).write(to: url, options: .atomic)
                result = data
            } catch {
                thrown = error
            }
        }
        if let error = thrown ?? coordinationError { throw error }
        return result
    }

    private static func read(_ url: URL) throws -> CoffeeData {
        guard FileManager.default.fileExists(atPath: url.path) else { return CoffeeData() }
        return try JSONDecoder().decode(CoffeeData.self, from: Data(contentsOf: url))
    }
}
