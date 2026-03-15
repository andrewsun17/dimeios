//
//  AlternativesScrollView.swift
//  Dime
//

import SwiftUI

struct AlternativesScrollView: View {
    let alternatives: [DateStop]
    let onSelect: (DateStop) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Swap for another spot", systemImage: "arrow.left.arrow.right")
                .font(.dime(size: 12, weight: .semibold))
                .foregroundStyle(Color.dimeSub)

            ScrollView(.horizontal, showsIndicators: true) {
                HStack(spacing: 10) {
                    ForEach(alternatives) { alt in
                        AltCard(stop: alt) { onSelect(alt) }
                    }
                }
                .padding(.horizontal, 1)
            }
            .scrollIndicators(.visible, axes: .horizontal)
        }
    }
}

// MARK: – Alternative mini card

private struct AltCard: View {
    let stop: DateStop
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 6) {
                photoHeader

                VStack(alignment: .leading, spacing: 2) {
                    Text(stop.venueName)
                        .font(.dime(size: 12, weight: .bold))
                        .foregroundStyle(Color.dimeText)
                        .lineLimit(2)
                        .frame(width: 130, alignment: .leading)

                    Text(stop.priceRangeText)
                        .font(.dime(size: 11))
                        .foregroundStyle(Color.dimeSub)

                    StarRatingView(rating: stop.rating, reviewCount: stop.reviewCount, starSize: 10, compact: true)
                }
                .padding(.horizontal, 4)
            }
        }
        .buttonStyle(.plain)
        .frame(width: 138)
        .padding(8)
        .background(Color.dimeCard)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(Color.dimeSeparator, lineWidth: 1)
        )
    }

    @ViewBuilder
    private var photoHeader: some View {
        if let imageURL = stop.photoURLs.first {
            AsyncImage(url: imageURL) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .empty:
                    Color(.systemGray5).shimmer(active: true)
                case .failure:
                    fallbackPhoto
                @unknown default:
                    fallbackPhoto
                }
            }
            .frame(width: 130, height: 80)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        } else {
            fallbackPhoto
        }
    }

    private var fallbackPhoto: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.dimeRedLight)
                .frame(width: 130, height: 80)
            Image(systemName: stop.category.icon)
                .font(.dime(size: 24))
                .foregroundStyle(Color.dimeRed)
        }
    }
}

#Preview {
    AlternativesScrollView(
        alternatives: [MockData.alt_ramen, MockData.alt_uchi],
        onSelect: { _ in }
    )
    .padding()
}
