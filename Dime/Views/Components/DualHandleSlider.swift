//
//  DualHandleSlider.swift
//  Dime
//

import SwiftUI

struct DualHandleSlider: View {
    @Binding var lowerValue: Double
    @Binding var upperValue: Double
    let range: ClosedRange<Double>
    var step: Double = 5

    private let trackH: CGFloat  = 4
    private let thumbD: CGFloat  = 26

    var body: some View {
        GeometryReader { geo in
            let trackWidth = geo.size.width - thumbD

            ZStack(alignment: .leading) {
                // Background track
                Capsule()
                    .fill(Color(.systemGray4))
                    .frame(height: trackH)
                    .padding(.horizontal, thumbD / 2)

                // Active range fill
                Capsule()
                    .fill(Color.dimeRed)
                    .frame(width: upperOffset(trackWidth) - lowerOffset(trackWidth), height: trackH)
                    .offset(x: thumbD / 2 + lowerOffset(trackWidth))

                // Lower handle
                thumb(value: lowerValue)
                    .offset(x: lowerOffset(trackWidth))
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { drag in
                                let new = clampedValue(from: drag.location.x, in: trackWidth)
                                lowerValue = min(new, upperValue - step)
                            }
                    )

                // Upper handle
                thumb(value: upperValue)
                    .offset(x: upperOffset(trackWidth))
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { drag in
                                let new = clampedValue(from: drag.location.x, in: trackWidth)
                                upperValue = max(new, lowerValue + step)
                            }
                    )
            }
        }
        .frame(height: thumbD)
    }

    // MARK: – Helpers

    @ViewBuilder
    private func thumb(value: Double) -> some View {
        ZStack {
            Circle()
                .fill(.white)
                .shadow(color: .black.opacity(0.18), radius: 4, y: 2)
            Circle()
                .strokeBorder(Color.dimeRed, lineWidth: 2.5)
        }
        .frame(width: thumbD, height: thumbD)
    }

    private func lowerOffset(_ width: CGFloat) -> CGFloat {
        CGFloat((lowerValue - range.lowerBound) / (range.upperBound - range.lowerBound)) * width
    }

    private func upperOffset(_ width: CGFloat) -> CGFloat {
        CGFloat((upperValue - range.lowerBound) / (range.upperBound - range.lowerBound)) * width
    }

    private func clampedValue(from x: CGFloat, in width: CGFloat) -> Double {
        let ratio = Double(max(0, min(x, width)) / width)
        let raw   = range.lowerBound + ratio * (range.upperBound - range.lowerBound)
        let stepped = (raw / step).rounded() * step
        return min(max(stepped, range.lowerBound), range.upperBound)
    }
}

#Preview {
    @Previewable @State var lo: Double = 20
    @Previewable @State var hi: Double = 100
    VStack(spacing: 20) {
        DualHandleSlider(lowerValue: $lo, upperValue: $hi, range: 0...200)
            .padding(.horizontal)
        Text("$\(Int(lo)) – $\(Int(hi))")
            .font(.headline)
    }
    .padding()
}
