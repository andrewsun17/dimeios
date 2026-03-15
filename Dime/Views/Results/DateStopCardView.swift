//
//  DateStopCardView.swift
//  Dime
//

import SwiftUI

struct DateStopCardView: View {
    let stop: DateStop
    let stopNumber: Int
    let canMoveUp: Bool
    let canMoveDown: Bool
    let onMoveUp: () -> Void
    let onMoveDown: () -> Void
    let onRemove: () -> Void
    let onSwapAlternative: (DateStop) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // MARK: Photo strip
            photoStrip

            // MARK: Content
            VStack(alignment: .leading, spacing: 10) {

                // Stop number + name + trash
                HStack(alignment: .top, spacing: 10) {
                    Text("\(stopNumber)")
                        .font(.dime(size: 13, weight: .black))
                        .foregroundStyle(.white)
                        .frame(width: 24, height: 24)
                        .background(Color.dimeRed)
                        .clipShape(Circle())

                    VStack(alignment: .leading, spacing: 2) {
                        if let url = stop.websiteURL {
                            Link(destination: url) {
                                Text(stop.venueName)
                                    .font(.dime(.headline, weight: .bold))
                                    .foregroundStyle(Color.dimeText)
                                    .underline(color: Color.dimeRed.opacity(0.4))
                                    .multilineTextAlignment(.leading)
                            }
                        } else {
                            Text(stop.venueName)
                                .font(.dime(.headline, weight: .bold))
                                .foregroundStyle(Color.dimeText)
                        }

                        if let sub = stop.subcategory {
                            Text(sub.rawValue)
                                .font(.dime(size: 12))
                                .foregroundStyle(Color.dimeSub)
                        }

                        StarRatingView(
                            rating: stop.rating,
                            reviewCount: stop.reviewCount,
                            starSize: 12
                        )
                    }

                    Spacer()

                    HStack(spacing: 6) {
                        Button(action: onMoveUp) {
                            Image(systemName: "chevron.up")
                                .font(.dime(size: 12, weight: .semibold))
                                .foregroundStyle(canMoveUp ? Color.dimeSub : Color(.systemGray4))
                                .padding(8)
                                .background(Color(.systemGray6))
                                .clipShape(Circle())
                        }
                        .disabled(!canMoveUp)

                        Button(action: onMoveDown) {
                            Image(systemName: "chevron.down")
                                .font(.dime(size: 12, weight: .semibold))
                                .foregroundStyle(canMoveDown ? Color.dimeSub : Color(.systemGray4))
                                .padding(8)
                                .background(Color(.systemGray6))
                                .clipShape(Circle())
                        }
                        .disabled(!canMoveDown)

                        Button(action: onRemove) {
                            Image(systemName: "trash")
                                .font(.dime(size: 14))
                                .foregroundStyle(Color.dimeSub)
                                .padding(8)
                                .background(Color(.systemGray6))
                                .clipShape(Circle())
                        }
                    }
                }

                // Description
                Text(stop.description)
                    .font(.dime(.subheadline))
                    .foregroundStyle(Color.dimeSub)
                    .lineLimit(3)

                Divider()

                // Address + rating + price
                HStack(alignment: .top, spacing: 0) {
                    // Address
                    Label(stop.address, systemImage: "mappin.circle.fill")
                        .font(.dime(size: 12))
                        .foregroundStyle(Color.dimeSub)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                HStack {
                    Spacer()
                    Text(stop.priceRangeText)
                        .font(.dime(size: 13, weight: .semibold))
                        .foregroundStyle(Color.dimeRed)
                }

                // Alternatives
                if !stop.alternatives.isEmpty {
                    AlternativesScrollView(
                        alternatives: stop.alternatives,
                        onSelect: onSwapAlternative
                    )
                }
            }
            .padding(16)
        }
        .cardStyle()
    }

    // MARK: – Photo strip

    @ViewBuilder
    private var photoStrip: some View {
        if stop.photoURLs.isEmpty {
            // Placeholder when no photos
            ZStack {
                Color.dimeRedLight
                    .frame(maxWidth: .infinity)
                    .frame(height: 180)
                VStack(spacing: 8) {
                    Image(systemName: stop.category.icon)
                        .font(.dime(size: 40))
                        .foregroundStyle(Color.dimeRed)
                    Text(stop.venueName)
                        .font(.dime(.footnote, weight: .medium))
                        .foregroundStyle(Color.dimeRed.opacity(0.7))
                }
            }
            .clipShape(UnevenRoundedRectangle(
                topLeadingRadius: 16,
                topTrailingRadius: 16
            ))
        } else {
            GeometryReader { geo in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 4) {
                        ForEach(Array(stop.photoURLs.prefix(5).enumerated()), id: \.offset) { _, url in
                            let photoWidth: CGFloat = stop.photoURLs.count == 1 ? geo.size.width : 240
                            AsyncImage(url: url) { phase in
                                switch phase {
                                case .success(let img):
                                    img.resizable().scaledToFill()
                                case .failure:
                                    Color(.systemGray5)
                                case .empty:
                                    Color(.systemGray5).shimmer(active: true)
                                @unknown default:
                                    Color(.systemGray5)
                                }
                            }
                            .frame(width: photoWidth, height: 180)
                            .clipped()
                        }
                    }
                }
            }
            .frame(height: 180)
            .clipShape(UnevenRoundedRectangle(
                topLeadingRadius: 16,
                topTrailingRadius: 16
            ))
        }
    }
}

#Preview {
    ScrollView {
        DateStopCardView(
            stop: MockData.stops[0],
            stopNumber: 1,
            canMoveUp: false,
            canMoveDown: true,
            onMoveUp: {},
            onMoveDown: {},
            onRemove: {},
            onSwapAlternative: { _ in }
        )
        .padding()
    }
}
