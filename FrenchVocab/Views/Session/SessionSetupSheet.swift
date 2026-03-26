import SwiftUI
import SwiftData

struct SessionSetupSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    let category: Category

    @State private var onlyNotLearned = false
    @State private var cardCount = 10
    @State private var showSession = false

    private var availableItems: [VocabItem] {
        let textItems = category.items.filter { !$0.isImageOnly }
        if onlyNotLearned {
            let notLearnedIds = PersistenceService.notLearnedIds(from: textItems.map(\.id), in: context)
            return textItems.filter { notLearnedIds.contains($0.id) }
        }
        return textItems
    }

    private var maxCards: Int { max(1, availableItems.count) }

    private var sessionItems: [VocabItem] {
        Array(availableItems.prefix(cardCount))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle(isOn: $onlyNotLearned) {
                        Label("Not-learned cards only", systemImage: "bookmark.slash")
                    }
                    .onChange(of: onlyNotLearned) { _, _ in
                        cardCount = min(cardCount, maxCards)
                    }
                } header: {
                    Text("Filter")
                }

                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Number of cards")
                            Spacer()
                            Text("\(cardCount)")
                                .foregroundStyle(.indigo)
                                .fontWeight(.semibold)
                        }
                        Slider(
                            value: Binding(
                                get: { Double(cardCount) },
                                set: { cardCount = Int($0) }
                            ),
                            in: 1...Double(maxCards),
                            step: 1
                        )
                        .tint(.indigo)
                        HStack {
                            Text("1")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text("\(maxCards)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text("Session size")
                } footer: {
                    Text("\(availableItems.count) cards available with current filters")
                }

                Section {
                    VStack(spacing: 4) {
                        HStack {
                            Text("Category")
                            Spacer()
                            Text(category.nameFR)
                                .foregroundStyle(.secondary)
                        }
                        HStack {
                            Text("Cards in session")
                            Spacer()
                            Text("\(sessionItems.count)")
                                .foregroundStyle(.secondary)
                        }
                    }
                } header: {
                    Text("Summary")
                }
            }
            .navigationTitle("Session Setup")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) {
                Button {
                    showSession = true
                } label: {
                    Label("Start \(sessionItems.count) cards", systemImage: "play.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(sessionItems.isEmpty ? Color.gray : Color.indigo)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .padding(.horizontal)
                        .padding(.bottom, 8)
                }
                .disabled(sessionItems.isEmpty)
                .background(.background)
            }
            .fullScreenCover(isPresented: $showSession) {
                LearningSessionView(items: sessionItems, categoryName: category.nameFR)
            }
        }
    }
}
