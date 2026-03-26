import Foundation
import SwiftData

// MARK: - Static data (decoded from vocabulary.json)

struct VocabCatalog: Decodable {
    let categories: [Category]
}

struct Category: Identifiable, Decodable {
    let id: String
    let nameFR: String
    let nameEN: String
    let icon: String
    let items: [VocabItem]
}

struct VocabItem: Identifiable, Decodable {
    let id: String
    let french: String
    let english: String
    let imageName: String?

    var isImageOnly: Bool { french.isEmpty && imageName != nil }
    var hasImage: Bool { imageName != nil }
}

// MARK: - Persisted learned state (SwiftData)

@Model
final class LearnedRecord {
    @Attribute(.unique) var itemId: String
    var isLearned: Bool
    var lastSeenAt: Date

    init(itemId: String, isLearned: Bool) {
        self.itemId = itemId
        self.isLearned = isLearned
        self.lastSeenAt = Date()
    }
}
