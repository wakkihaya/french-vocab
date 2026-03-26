import SwiftUI
import SwiftData

struct CategoryListView: View {
    @Environment(\.modelContext) private var context
    @Environment(DataService.self) private var dataService

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    @State private var selectedCategory: Category?

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(dataService.categories) { category in
                        Button {
                            selectedCategory = category
                        } label: {
                            CategoryCardView(category: category)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
            }
            .navigationTitle("Vocabulaire")
            .background(Color(.systemGroupedBackground))
            .sheet(item: $selectedCategory) { category in
                SessionSetupSheet(category: category)
            }
        }
    }
}

// MARK: - Category Card

struct CategoryCardView: View {
    @Environment(\.modelContext) private var context
    let category: Category

    private var itemIds: [String] { category.items.map(\.id) }

    private var learnedCount: Int {
        PersistenceService.learnedCount(for: itemIds, in: context)
    }

    private var progress: Double {
        guard !itemIds.isEmpty else { return 0 }
        return Double(learnedCount) / Double(itemIds.count)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: category.icon)
                    .font(.title2)
                    .foregroundStyle(.indigo)
                Spacer()
                Text("\(learnedCount)/\(itemIds.count)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(category.nameFR)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                Text(category.nameEN)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ProgressView(value: progress)
                .tint(progressColor(progress))
                .scaleEffect(x: 1, y: 1.5, anchor: .center)
        }
        .padding(14)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.07), radius: 6, x: 0, y: 2)
    }

    private func progressColor(_ p: Double) -> Color {
        p >= 1.0 ? .green : p > 0 ? .indigo : .gray.opacity(0.4)
    }
}
