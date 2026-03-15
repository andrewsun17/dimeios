//
//  View+Extensions.swift
//  Dime
//

import SwiftUI

// MARK: – Shimmer / skeleton

extension View {
    func shimmer(active: Bool) -> some View {
        self.modifier(ShimmerModifier(isActive: active))
    }

    func cardStyle() -> some View {
        self
            .background(Color.dimeCard)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.07), radius: 8, x: 0, y: 4)
    }

    func dimePrimaryButton() -> some View {
        self
            .font(.dime(.headline, weight: .bold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.dimeRed)
            .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

private struct ShimmerModifier: ViewModifier {
    let isActive: Bool
    @State private var phase: CGFloat = 0

    func body(content: Content) -> some View {
        if isActive {
            content
                .overlay(
                    LinearGradient(
                        gradient: Gradient(stops: [
                            .init(color: .clear, location: phase - 0.3),
                            .init(color: .white.opacity(0.5), location: phase),
                            .init(color: .clear, location: phase + 0.3)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .allowsHitTesting(false)
                )
                .onAppear {
                    withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: false)) {
                        phase = 1.4
                    }
                }
        } else {
            content
        }
    }
}
