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
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Text("Tap a category to start learning ✨")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 12)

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
                    .padding(.horizontal, 16)
                }
                .padding(.top, 4)
            }
            .navigationTitle("🇫🇷 Vocabulaire")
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
    private var learnedCount: Int { PersistenceService.learnedCount(for: itemIds, in: context) }
    private var progress: Double {
        guard !itemIds.isEmpty else { return 0 }
        return Double(learnedCount) / Double(itemIds.count)
    }

    private static let accentColors: [Color] = [
        .pink, .teal, .orange, .blue, .purple, .red, .green, .indigo, .mint, .cyan
    ]

    private var accent: Color {
        let idx = abs(category.id.hashValue) % Self.accentColors.count
        return Self.accentColors[idx]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                ZStack {
                    Circle()
                        .fill(accent.opacity(0.15))
                        .frame(width: 46, height: 46)
                    Image(systemName: category.icon)
                        .font(.title3)
                        .foregroundStyle(accent)
                }
                Spacer()
                Text("\(learnedCount)/\(itemIds.count)")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(accent)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(accent.opacity(0.1))
                    .clipShape(Capsule())
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(category.nameFR)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                Text(category.nameEN)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ProgressView(value: progress)
                .tint(progress >= 1.0 ? .green : accent)
                .scaleEffect(x: 1, y: 1.8, anchor: .center)
        }
        .padding(16)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .shadow(color: accent.opacity(0.22), radius: 10, x: 0, y: 5)
    }
}
