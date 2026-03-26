import SwiftUI
import SwiftData

struct LearningSessionView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    let items: [VocabItem]
    let categoryName: String

    @State private var currentIndex = 0
    @State private var learnedIds: Set<String> = []
    @State private var notLearnedIds: Set<String> = []
    @State private var showSummary = false
    @State private var dragOffset: CGSize = .zero
    @State private var cardRotation: Double = 0

    // Swipe threshold in points
    private let swipeThreshold: CGFloat = 100

    private var progress: Double {
        guard !items.isEmpty else { return 0 }
        return Double(currentIndex) / Double(items.count)
    }

    private var isDone: Bool { currentIndex >= items.count }

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            VStack(spacing: 0) {
                // Top bar
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("Card \(currentIndex + 1) of \(items.count)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(Capsule())
                }
                .padding(.horizontal)
                .padding(.top, 16)

                // Progress bar
                ProgressView(value: progress)
                    .tint(.purple)
                    .padding(.horizontal)
                    .padding(.top, 10)

                Spacer()

                // Card stack
                ZStack {
                    // Background cards (peek)
                    ForEach(peekIndices, id: \.self) { offset in
                        let idx = currentIndex + offset
                        if idx < items.count {
                            VocabCardView(item: items[idx], isFlipped: false)
                                .scaleEffect(1 - CGFloat(offset) * 0.04)
                                .offset(y: CGFloat(offset) * 12)
                                .zIndex(Double(-offset))
                        }
                    }

                    // Active card
                    if currentIndex < items.count {
                        VocabCardView(item: items[currentIndex], isFlipped: false)
                            .offset(dragOffset)
                            .rotationEffect(.degrees(cardRotation))
                            .zIndex(10)
                            .gesture(
                                DragGesture()
                                    .onChanged { value in
                                        dragOffset = value.translation
                                        cardRotation = Double(value.translation.width / 20)
                                    }
                                    .onEnded { value in
                                        handleSwipe(translation: value.translation)
                                    }
                            )
                            .overlay(swipeIndicatorOverlay)
                            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: dragOffset)
                    }
                }
                .frame(height: 460)
                .padding(.horizontal, 24)

                Spacer()

                // Action hints
                HStack {
                    VStack(spacing: 4) {
                        Text("👈")
                            .font(.title3)
                        Text("Not yet")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.red.opacity(0.8))
                    }
                    Spacer()
                    VStack(spacing: 4) {
                        Text("👉")
                            .font(.title3)
                        Text("Got it!")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.green.opacity(0.8))
                    }
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 32)
            }
        }
        .onChange(of: isDone) { _, done in
            if done { showSummary = true }
        }
        .fullScreenCover(isPresented: $showSummary) {
            SessionSummaryView(
                totalCount: items.count,
                learnedIds: learnedIds,
                notLearnedIds: notLearnedIds,
                categoryName: categoryName
            ) {
                dismiss()
            }
        }
    }

    // Show 2 peek cards behind active
    private var peekIndices: [Int] { [1, 2] }

    @ViewBuilder
    private var swipeIndicatorOverlay: some View {
        let swipeRight = dragOffset.width > 40
        let swipeLeft = dragOffset.width < -40
        ZStack {
            if swipeRight {
                RoundedRectangle(cornerRadius: 26)
                    .fill(Color.green.opacity(min(0.35, Double((dragOffset.width - 40) / 150))))
                Text("👍")
                    .font(.system(size: 64))
                    .opacity(min(1, Double((dragOffset.width - 40) / 100)))
            } else if swipeLeft {
                RoundedRectangle(cornerRadius: 26)
                    .fill(Color.red.opacity(min(0.35, Double((-dragOffset.width - 40) / 150))))
                Text("👎")
                    .font(.system(size: 64))
                    .opacity(min(1, Double((-dragOffset.width - 40) / 100)))
            }
        }
    }

    private func handleSwipe(translation: CGSize) {
        guard currentIndex < items.count else { return }
        let item = items[currentIndex]

        if translation.width > swipeThreshold {
            // Swipe right → learned
            animateCardOut(direction: .right) {
                learnedIds.insert(item.id)
                PersistenceService.setLearned(item.id, learned: true, in: context)
                advance()
            }
        } else if translation.width < -swipeThreshold {
            // Swipe left → not learned
            animateCardOut(direction: .left) {
                notLearnedIds.insert(item.id)
                PersistenceService.setLearned(item.id, learned: false, in: context)
                advance()
            }
        } else {
            // Snap back
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                dragOffset = .zero
                cardRotation = 0
            }
        }
    }

    private func animateCardOut(direction: SwipeDirection, completion: @escaping () -> Void) {
        let exitX: CGFloat = direction == .right ? 600 : -600
        withAnimation(.easeIn(duration: 0.25)) {
            dragOffset = CGSize(width: exitX, height: dragOffset.height)
            cardRotation = direction == .right ? 20 : -20
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            dragOffset = .zero
            cardRotation = 0
            completion()
        }
    }

    private func advance() {
        currentIndex += 1
    }

    private enum SwipeDirection { case left, right }
}
