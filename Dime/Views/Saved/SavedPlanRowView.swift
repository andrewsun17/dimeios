//
//  SavedPlanRowView.swift
//  Dime
//

import SwiftUI

struct SavedPlanRowView: View {
    let plan: DatePlan
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                thumbnail

                VStack(alignment: .leading, spacing: 4) {
                    Text(planTitle)
                        .font(.dime(.title3, weight: .black))
                        .foregroundStyle(Color.dimeText)

                    Text(plan.date.formatted(.dateTime.month(.wide).day().year()).uppercased())
                        .font(.dime(size: 11, weight: .bold))
                        .foregroundStyle(Color.dimeSub)
                        .kerning(0.8)
                }

                Spacer()

                Button(role: .destructive, action: onDelete) {
                    Image(systemName: "trash.circle.fill")
                        .font(.dime(size: 22, weight: .bold))
                        .foregroundStyle(Color.dimeRed)
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 8) {
                chip(
                    text: locationChipText,
                    icon: "mappin.and.ellipse",
                    fg: Color.dimeSub,
                    bg: Color(.systemGray6)
                )
                chip(
                    text: "$\(Int(plan.totalCostMin))-\(Int(plan.totalCostMax))",
                    icon: "dollarsign",
                    fg: Color.green,
                    bg: Color.green.opacity(0.12)
                )
                chip(
                    text: "\(plan.stops.count) \(plan.stops.count == 1 ? "Spot" : "Spots")",
                    icon: nil,
                    fg: Color.purple,
                    bg: Color.purple.opacity(0.12)
                )
            }

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                ForEach(Array(plan.stops.prefix(3).enumerated()), id: \.offset) { idx, stop in
                    HStack(spacing: 10) {
                        Text("\(idx + 1)")
                            .font(.dime(size: 16, weight: .bold))
                            .foregroundStyle(Color(.systemGray4))
                            .frame(width: 16, alignment: .leading)
                        Text(stop.venueName)
                            .font(.dime(.headline, weight: .semibold))
                            .foregroundStyle(Color.dimeText)
                            .lineLimit(1)
                    }
                }
            }
        }
        .padding(16)
        .cardStyle()
    }

    private var planTitle: String {
        guard let first = plan.stops.first else { return "Saved Date Plan" }
        return plan.stops.count > 1 ? "\(first.venueName) & More" : first.venueName
    }

    private var locationChipText: String {
        let trimmed = plan.location.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Unknown" : trimmed
    }

    @ViewBuilder
    private func chip(text: String, icon: String?, fg: Color, bg: Color) -> some View {
        HStack(spacing: 5) {
            if let icon {
                Image(systemName: icon)
                    .font(.dime(size: 12, weight: .bold))
            }
            Text(text)
                .font(.dime(size: 12, weight: .bold))
                .lineLimit(1)
        }
        .foregroundStyle(fg)
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(bg)
        .clipShape(Capsule())
    }

    @ViewBuilder
    private var thumbnail: some View {
        if let firstPhotoURL = plan.firstPhotoURL {
            AsyncImage(url: firstPhotoURL) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .empty:
                    Color(.systemGray5).shimmer(active: true)
                case .failure:
                    fallbackThumbnail
                @unknown default:
                    fallbackThumbnail
                }
            }
            .frame(width: 76, height: 76)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        } else {
            fallbackThumbnail
        }
    }

    private var fallbackThumbnail: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.dimeRedLight)
                .frame(width: 76, height: 76)
            Image(systemName: plan.stops.first?.category.icon ?? "heart.fill")
                .font(.dime(size: 24))
                .foregroundStyle(Color.dimeRed)
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        ForEach(MockData.savedPlans) { plan in
            SavedPlanRowView(plan: plan, onDelete: {})
        }
    }
    .padding()
}
