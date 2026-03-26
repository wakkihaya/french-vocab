import SwiftUI

struct SessionSummaryView: View {
    let totalCount: Int
    let learnedIds: Set<String>
    let notLearnedIds: Set<String>
    let categoryName: String
    let onDone: () -> Void

    private var learnedCount: Int { learnedIds.count }
    private var notLearnedCount: Int { notLearnedIds.count }
    private var skippedCount: Int { totalCount - learnedCount - notLearnedCount }
    private var learnedRatio: Double {
        totalCount == 0 ? 0 : Double(learnedCount) / Double(totalCount)
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Trophy / icon
            ZStack {
                Circle()
                    .fill(trophyColor.opacity(0.12))
                    .frame(width: 120, height: 120)
                Circle()
                    .fill(trophyColor.opacity(0.08))
                    .frame(width: 90, height: 90)
                Text(trophyEmoji)
                    .font(.system(size: 52))
            }
            .padding(.bottom, 16)

            Text(trophyTitle)
                .font(.title.bold())
                .padding(.bottom, 4)

            Text(categoryName)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.bottom, 32)

            // Stats grid
            HStack(spacing: 12) {
                StatCard(count: learnedCount, label: "Learned", color: .green, emoji: "✅")
                StatCard(count: notLearnedCount, label: "Not yet", color: .red, emoji: "❌")
                if skippedCount > 0 {
                    StatCard(count: skippedCount, label: "Skipped", color: .orange, emoji: "⏭️")
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 32)

            // Progress arc
            ZStack {
                Circle()
                    .stroke(Color.secondary.opacity(0.15), lineWidth: 10)
                Circle()
                    .trim(from: 0, to: learnedRatio)
                    .stroke(trophyColor, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 1), value: learnedRatio)
                VStack(spacing: 2) {
                    Text("\(Int(learnedRatio * 100))%")
                        .font(.title2.bold())
                    Text("learned")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 120, height: 120)
            .padding(.bottom, 40)

            Spacer()

            // Done button
            Button(action: onDone) {
                HStack(spacing: 8) {
                    Text("🎉")
                    Text("Done")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    LinearGradient(colors: [.purple, .indigo], startPoint: .leading, endPoint: .trailing)
                )
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .padding(.horizontal)
                .padding(.bottom, 8)
            }
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
    }

    private var trophyColor: Color {
        learnedRatio >= 0.8 ? .green : learnedRatio >= 0.5 ? .indigo : .orange
    }

    private var trophyEmoji: String {
        learnedRatio >= 0.8 ? "🏆" : learnedRatio >= 0.5 ? "⭐️" : "🔥"
    }

    private var trophyTitle: String {
        learnedRatio >= 0.8 ? "Excellent! 🎉" : learnedRatio >= 0.5 ? "Good job! 💪" : "Keep going! 🚀"
    }
}

// MARK: - Stat Card

private struct StatCard: View {
    let count: Int
    let label: String
    let color: Color
    let emoji: String

    var body: some View {
        VStack(spacing: 6) {
            Text(emoji)
                .font(.title2)
            Text("\(count)")
                .font(.title2.bold())
                .foregroundStyle(color)
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}
