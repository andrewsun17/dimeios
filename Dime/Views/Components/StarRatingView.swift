//
//  StarRatingView.swift
//  Dime
//

import SwiftUI

struct StarRatingView: View {
    let rating: Double
    let reviewCount: Int
    var starSize: CGFloat = 12
    var compact: Bool = false

    private var filledStars: Int { Int(rating.rounded()) }

    var body: some View {
        HStack(spacing: 3) {
            HStack(spacing: 2) {
                ForEach(1...5, id: \.self) { star in
                    Image(systemName: star <= filledStars ? "star.fill" : "star")
                        .font(.dime(size: starSize))
                        .foregroundStyle(star <= filledStars ? Color(red: 1, green: 0.75, blue: 0) : Color.dimeSub)
                }
            }

            Text(String(format: "%.1f", rating))
                .font(.dime(size: starSize + 1, weight: .semibold))
                .foregroundStyle(Color.dimeText)

            if !compact {
                Text("(\(reviewCountText))")
                    .font(.dime(size: starSize))
                    .foregroundStyle(Color.dimeSub)
            }
        }
    }

    private var reviewCountText: String {
        reviewCount >= 1000
            ? String(format: "%.1fk", Double(reviewCount) / 1000)
            : "\(reviewCount)"
    }
}

#Preview {
    VStack(spacing: 12) {
        StarRatingView(rating: 4.7, reviewCount: 1340)
        StarRatingView(rating: 3.5, reviewCount: 230, starSize: 14, compact: true)
    }
    .padding()
}
