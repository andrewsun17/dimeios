//
//  ResultsHeaderView.swift
//  Dime
//

import SwiftUI

struct ResultsHeaderView: View {
    let plan: DatePlan
    let onRoute: () -> Void
    let onSave: () -> Void
    let onCalendar: () -> Void
    let onShare: () -> Void
    var isSaved: Bool = false
    var feedbackMessage: String? = nil
    var feedbackIsError: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Date on \(dateTitle)")
                .font(.dime(size: 38, weight: .black))
                .foregroundStyle(Color.dimeText)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            Text(plan.location)
                .font(.dime(size: 17, weight: .semibold))
                .foregroundStyle(Color.dimeSub)

            HStack(alignment: .top, spacing: 16) {
                weatherSummaryCard
                    .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .trailing, spacing: 16) {
                    actionLink(title: "view route", icon: "paperplane", action: onRoute)
                    actionLink(
                        title: isSaved ? "saved" : "save to favorites",
                        icon: isSaved ? "heart.fill" : "heart",
                        action: onSave
                    )
                    actionLink(title: "add to calendar", icon: "calendar", action: onCalendar)
                    actionLink(title: "share plan", icon: "square.and.arrow.up", action: onShare)
                }
            }
            .padding(18)
            .cardStyle()

            Text("Estimated Total: \(plan.totalCostText)")
                .font(.dime(size: 26, weight: .heavy))
                .foregroundStyle(Color.green)
                .lineLimit(1)
                .minimumScaleFactor(0.55)
                .allowsTightening(true)
                .padding(.vertical, 10)
                .padding(.horizontal, 18)
                .background(Color.green.opacity(0.14))
                .clipShape(Capsule())

            // Lightweight usage hints block (matches the reference style).
            VStack(spacing: 12) {
                HStack(spacing: 18) {
                    helperTile(icon: "chevron.up", text: "click arrows to reorder your date flow")
                    helperTile(icon: "arrow.left.arrow.right", text: "swipe candidates below to swap options")
                }
                HStack(spacing: 18) {
                    helperTile(icon: "heart", text: "tap the heart to save this plan to favorites")
                    helperTile(icon: "arrow.up.right.square", text: "click the venue name to view website & details")
                }
            }
            .padding(.top, 4)

            if let feedbackMessage, !feedbackMessage.isEmpty {
                Text(feedbackMessage)
                    .font(.dime(size: 13, weight: .semibold))
                    .foregroundStyle(feedbackIsError ? Color.red : Color.green)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background((feedbackIsError ? Color.red : Color.green).opacity(0.12))
                    .clipShape(Capsule())
            }
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var weatherSummaryCard: some View {
        if let weather = plan.weatherInfo {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.blue.opacity(0.14))
                        .frame(width: 76, height: 76)
                    Image(systemName: weather.sfSymbol)
                        .symbolRenderingMode(.multicolor)
                        .font(.dime(size: 44, weight: .regular))
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(weather.tempRangeText)
                        .font(.dime(size: 22, weight: .black))
                        .foregroundStyle(Color.dimeText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.45)
                        .allowsTightening(true)
                        .monospacedDigit()
                    Text(weather.condition.lowercased())
                        .font(.dime(size: 19, weight: .medium))
                        .foregroundStyle(Color.dimeSub)
                }
            }
        } else {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.gray.opacity(0.14))
                        .frame(width: 76, height: 76)
                    Image(systemName: "cloud.sun")
                        .font(.dime(size: 40))
                        .foregroundStyle(Color.dimeSub)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Weather unavailable")
                        .font(.dime(size: 24, weight: .bold))
                        .foregroundStyle(Color.dimeText)
                    Text("No forecast for this date yet")
                        .font(.dime(size: 17))
                        .foregroundStyle(Color.dimeSub)
                }
            }
        }
    }

    @ViewBuilder
    private func actionLink(
        title: String,
        icon: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Text(title)
                    .font(.dime(size: 15, weight: .semibold))
                Image(systemName: icon)
                    .font(.dime(size: 18, weight: .medium))
            }
            .foregroundStyle(Color.dimeRed)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func helperTile(icon: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.dime(size: 13, weight: .bold))
                .foregroundStyle(Color(.systemGray3))
                .frame(width: 20, height: 20)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 6))
            Text(text)
                .font(.dime(size: 12, weight: .medium))
                .foregroundStyle(Color.dimeSub)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var dateTitle: String {
        plan.date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day().hour().minute())
    }
}

#Preview {
    ResultsHeaderView(
        plan: MockData.plan,
        onRoute: {},
        onSave: {},
        onCalendar: {},
        onShare: {}
    )
    .padding()
}
