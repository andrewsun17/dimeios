//
//  EmptyStateView.swift
//  Dime
//

import SwiftUI

struct EmptyStateView: View {
    let sfSymbol: String
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            ZStack {
                Circle()
                    .fill(Color.dimeRedLight)
                    .frame(width: 100, height: 100)
                Image(systemName: sfSymbol)
                    .font(.dime(size: 44, weight: .medium))
                    .foregroundStyle(Color.dimeRed)
            }

            VStack(spacing: 8) {
                Text(title)
                    .font(.dime(.title3, weight: .bold))
                    .foregroundStyle(Color.dimeText)

                Text(message)
                    .font(.dime(.subheadline))
                    .foregroundStyle(Color.dimeSub)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            if let title = actionTitle, let action {
                Button(action: action) {
                    Text(title)
                        .dimePrimaryButton()
                        .padding(.horizontal, 48)
                }
                .padding(.top, 8)
            }

            Spacer()
        }
    }
}

#Preview {
    EmptyStateView(
        sfSymbol: "heart.slash",
        title: "No saved plans yet",
        message: "Your saved date plans will appear here.",
        actionTitle: "Plan a date"
    ) {}
}
