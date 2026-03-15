//
//  SkeletonView.swift
//  Dime
//

import SwiftUI

// MARK: – Generic skeleton block

struct SkeletonBlock: View {
    var width: CGFloat? = nil
    var height: CGFloat = 16
    var cornerRadius: CGFloat = 8

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(Color(.systemGray5))
            .frame(width: width, height: height)
            .shimmer(active: true)
    }
}

// MARK: – Skeleton card (mimics DateStopCardView)

struct SkeletonCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Photo strip
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray5))
                .frame(maxWidth: .infinity)
                .frame(height: 180)
                .shimmer(active: true)

            VStack(alignment: .leading, spacing: 8) {
                SkeletonBlock(width: 200, height: 20)
                SkeletonBlock(height: 14)
                SkeletonBlock(width: 160, height: 14)
                HStack(spacing: 12) {
                    SkeletonBlock(width: 80, height: 14)
                    SkeletonBlock(width: 100, height: 14)
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .cardStyle()
    }
}

// MARK: – Full skeleton results screen

struct SkeletonResultsView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Header skeleton
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemGray5))
                    .frame(maxWidth: .infinity)
                    .frame(height: 110)
                    .shimmer(active: true)
                    .padding(.horizontal)

                ForEach(0..<3, id: \.self) { _ in
                    SkeletonCard()
                        .padding(.horizontal)
                }
            }
            .padding(.top)
        }
    }
}

#Preview {
    SkeletonResultsView()
}
