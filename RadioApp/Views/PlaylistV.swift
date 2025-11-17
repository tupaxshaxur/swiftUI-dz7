import SwiftUI

struct PlaylistV: View {
    let name: String
    let coverImage: URL
    let isFavorite: Bool
    let onFavoriteTap: () -> Void

    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack(alignment: .center, spacing: 0) {
                AsyncImage(url: coverImage) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .scaledToFit()
                    } else {
                        Color.gray.opacity(0.2)
                    }
                }
                .frame(width: 140, height: 100)
                .cornerRadius(16)

                Text(name)
                    .foregroundColor(.text_primary)
                    .bold()
                    .multilineTextAlignment(.center)
                    .frame(height: 70)
                    .padding(.top, 12)
                    .padding(.bottom, 6)
            }
            .padding(12)
            .background(Color.primary_color)
            .cornerRadius(24)
            .modifier(NeuShadow())
            .frame(maxWidth: 200, maxHeight: 400)

            Button(action: onFavoriteTap) {
                Image(systemName: isFavorite ? "heart.fill" : "heart")
                    .foregroundColor(.red)
                    .padding(8)
                    .background(Color.white.opacity(0.9))
                    .cornerRadius(16)
            }
            .padding(8)
        }
    }
}
