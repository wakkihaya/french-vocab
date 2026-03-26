import SwiftUI
import SwiftData

struct NotLearnedListView: View {
    @Environment(\.modelContext) private var context
    @Query private var learnedRecords: [LearnedRecord]

    @Environment(DataService.self) private var dataService

    private var notLearnedByCategory: [(Category, [VocabItem])] {
        let learnedIds = Set(learnedRecords.filter(\.isLearned).map(\.itemId))
        return dataService.categories.compactMap { cat in
            let items = cat.items.filter { !$0.isImageOnly && !learnedIds.contains($0.id) }
            return items.isEmpty ? nil : (cat, items)
        }
    }

    private var totalNotLearned: Int {
        notLearnedByCategory.reduce(0) { $0 + $1.1.count }
    }

    var body: some View {
        NavigationStack {
            Group {
                if notLearnedByCategory.isEmpty {
                    ContentUnavailableView(
                        "All Learned!",
                        systemImage: "trophy.fill",
                        description: Text("You've learned all vocabulary. Start a new session to review.")
                    )
                } else {
                    List {
                        ForEach(notLearnedByCategory, id: \.0.id) { category, items in
                            Section {
                                ForEach(items) { item in
                                    NotLearnedRow(item: item, category: category)
                                }
                            } header: {
                                HStack {
                                    Image(systemName: category.icon)
                                        .foregroundStyle(.indigo)
                                    Text(category.nameFR)
                                    Spacer()
                                    Text("\(items.count)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Not Learned")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if totalNotLearned > 0 {
                        Text("\(totalNotLearned) items")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }
}

// MARK: - Row

private struct NotLearnedRow: View {
    let item: VocabItem
    let category: Category

    @State private var isExpanded = false

    var body: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                isExpanded.toggle()
            }
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                if item.isImageOnly {
                    HStack {
                        Image(systemName: "photo")
                            .foregroundStyle(.indigo)
                        Text("Illustrated vocabulary page")
                            .font(.body)
                            .foregroundStyle(.primary)
                    }
                } else {
                    Text(item.french)
                        .font(.body.weight(.medium))
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)

                    if isExpanded {
                        Text(item.english)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                    } else {
                        Text("Tap to reveal translation")
                            .font(.caption)
                            .foregroundStyle(.indigo.opacity(0.7))
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
