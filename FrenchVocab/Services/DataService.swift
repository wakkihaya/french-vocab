import Foundation

@Observable
final class DataService {
    static let shared = DataService()

    private(set) var catalog: VocabCatalog = VocabCatalog(categories: [])

    private init() {
        load()
    }

    private func load() {
        guard let url = Bundle.main.url(forResource: "vocabulary", withExtension: "json") else {
            print("[DataService] vocabulary.json not found in bundle")
            return
        }
        do {
            let data = try Data(contentsOf: url)
            catalog = try JSONDecoder().decode(VocabCatalog.self, from: data)
        } catch {
            print("[DataService] Failed to decode vocabulary.json: \(error)")
        }
    }

    var categories: [Category] { catalog.categories }

    func category(id: String) -> Category? {
        categories.first { $0.id == id }
    }

    /// All items across all categories, flattened
    var allItems: [VocabItem] {
        categories.flatMap(\.items)
    }

    /// Returns the Category that owns a given item id
    func category(forItemId itemId: String) -> Category? {
        categories.first { cat in cat.items.contains { $0.id == itemId } }
    }
}
