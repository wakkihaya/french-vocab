import SwiftUI

struct VocabCardView: View {
    let item: VocabItem
    let isFlipped: Bool

    @State private var isRevealed = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 26)
                .fill(.background)
                .shadow(color: Color.purple.opacity(0.12), radius: 20, x: 0, y: 8)
                .shadow(color: .black.opacity(0.06), radius: 4, x: 0, y: 2)

            VStack(spacing: 16) {
                if item.isImageOnly {
                    // Full-page image card
                    imageView(name: item.imageName!)
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding(12)
                } else {
                    // Text card (optionally with image)
                    if let imgName = item.imageName {
                        imageView(name: imgName)
                            .scaledToFill()
                            .frame(height: 180)
                            .clipShape(RoundedRectangle(cornerRadius: 18))
                            .padding(.horizontal, 16)
                            .padding(.top, 16)
                    } else {
                        Spacer()
                    }

                    VStack(spacing: 8) {
                        Text(item.french)
                            .font(.title2.weight(.bold))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.primary)
                            .padding(.horizontal, 16)

                        if isRevealed {
                            Text(item.english)
                                .font(.title3)
                                .multilineTextAlignment(.center)
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 16)
                                .transition(.opacity.combined(with: .move(edge: .bottom)))
                        } else {
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    isRevealed = true
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    Text("👀")
                                    Text("Reveal translation")
                                        .font(.subheadline.weight(.medium))
                                }
                                .foregroundStyle(.purple)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                                .background(Color.purple.opacity(0.1))
                                .clipShape(Capsule())
                            }
                        }
                    }
                    .padding(.bottom, 20)

                    Spacer()
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear { isRevealed = false }
        .onChange(of: item.id) { _, _ in
            isRevealed = false
        }
    }

    @ViewBuilder
    private func imageView(name: String) -> some View {
        if let uiImage = loadImage(named: name) {
            Image(uiImage: uiImage)
                .resizable()
        } else {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.secondary.opacity(0.1))
                Image(systemName: "photo")
                    .font(.largeTitle)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func loadImage(named name: String) -> UIImage? {
        // Images are in the PageImages folder in the bundle
        if let url = Bundle.main.url(forResource: name, withExtension: nil, subdirectory: "PageImages") {
            return UIImage(contentsOfFile: url.path)
        }
        // Fallback: strip extension and try
        let base = (name as NSString).deletingPathExtension
        if let url = Bundle.main.url(forResource: base, withExtension: "jpg", subdirectory: "PageImages") {
            return UIImage(contentsOfFile: url.path)
        }
        return nil
    }
}
