import SwiftUI
import SwiftData

struct CategoryDetailView: View {
    @Environment(\.modelContext) private var context
    let category: Category

    @State private var showSessionSetup = false

    private var itemIds: [String] { category.items.map(\.id) }

    private var learnedCount: Int {
        PersistenceService.learnedCount(for: itemIds, in: context)
    }

    var body: some View {
        VStack(spacing: 0) {
            // Progress header
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(learnedCount) learned")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.green)
                    Text("\(itemIds.count - learnedCount) remaining")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                CircularProgressView(
                    progress: itemIds.isEmpty ? 0 : Double(learnedCount) / Double(itemIds.count)
                )
                .frame(width: 52, height: 52)
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
            .background(.background)

            Divider()

            // Vocab list
            List(category.items.filter { !$0.isImageOnly }) { item in
                VocabItemRow(item: item)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
            }
            .listStyle(.plain)

            // Start session button
            Button {
                showSessionSetup = true
            } label: {
                Label("Start Learning Session", systemImage: "play.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.indigo)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .padding(.horizontal)
                    .padding(.vertical, 12)
            }
            .background(.background)
        }
        .navigationTitle(category.nameFR)
        .navigationBarTitleDisplayMode(.large)
        .sheet(isPresented: $showSessionSetup) {
            SessionSetupSheet(category: category)
        }
    }
}

// MARK: - Vocab item row

struct VocabItemRow: View {
    @Environment(\.modelContext) private var context
    let item: VocabItem

    private var isLearned: Bool {
        PersistenceService.isLearned(item.id, in: context)
    }

    var body: some View {
        HStack(spacing: 12) {
            // Learned indicator
            Image(systemName: isLearned ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(isLearned ? .green : .secondary)
                .font(.title3)

            if item.isImageOnly {
                // Image-only card
                HStack {
                    Image(systemName: "photo")
                        .foregroundStyle(.secondary)
                    Text("Illustrated vocabulary page")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .italic()
                }
            } else {
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.french)
                        .font(.body.weight(.medium))
                    Text(item.english)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if item.hasImage {
                    Image(systemName: "photo")
                        .foregroundStyle(.indigo.opacity(0.6))
                        .font(.caption)
                }
            }
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 12)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Circular progress

struct CircularProgressView: View {
    let progress: Double

    var body: some View {
        ZStack {
            Circle()
                .stroke(.secondary.opacity(0.2), lineWidth: 5)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(progress >= 1 ? Color.green : Color.indigo, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut, value: progress)
            Text("\(Int(progress * 100))%")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(progress >= 1 ? .green : .indigo)
        }
    }
}
