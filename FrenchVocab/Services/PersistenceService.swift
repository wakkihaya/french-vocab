import SwiftData
import Foundation

/// Thin wrapper around SwiftData for reading/writing LearnedRecord.
/// Callers must inject a ModelContext obtained from the environment.
struct PersistenceService {

    static func record(for itemId: String, in context: ModelContext) -> LearnedRecord? {
        let descriptor = FetchDescriptor<LearnedRecord>(
            predicate: #Predicate { $0.itemId == itemId }
        )
        return try? context.fetch(descriptor).first
    }

    static func isLearned(_ itemId: String, in context: ModelContext) -> Bool {
        record(for: itemId, in: context)?.isLearned ?? false
    }

    static func setLearned(_ itemId: String, learned: Bool, in context: ModelContext) {
        if let existing = record(for: itemId, in: context) {
            existing.isLearned = learned
            existing.lastSeenAt = Date()
        } else {
            let rec = LearnedRecord(itemId: itemId, isLearned: learned)
            context.insert(rec)
        }
        try? context.save()
    }

    /// Fetch all item ids that are NOT learned (never seen or explicitly not-learned)
    static func notLearnedIds(from allIds: [String], in context: ModelContext) -> Set<String> {
        let descriptor = FetchDescriptor<LearnedRecord>(
            predicate: #Predicate { $0.isLearned == true }
        )
        let learnedIds = Set((try? context.fetch(descriptor).map(\.itemId)) ?? [])
        return Set(allIds).subtracting(learnedIds)
    }

    static func learnedCount(for categoryItemIds: [String], in context: ModelContext) -> Int {
        let descriptor = FetchDescriptor<LearnedRecord>(
            predicate: #Predicate { $0.isLearned == true }
        )
        let learnedIds = Set((try? context.fetch(descriptor).map(\.itemId)) ?? [])
        return categoryItemIds.filter { learnedIds.contains($0) }.count
    }
}
