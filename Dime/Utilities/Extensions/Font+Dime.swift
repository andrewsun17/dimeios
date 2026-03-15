//
//  Font+Dime.swift
//  Dime
//

import SwiftUI

extension Font {
    static func dime(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        Font.custom(dimeFontName(for: weight), size: size(for: style), relativeTo: style)
    }

    static func dime(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        Font.custom(dimeFontName(for: weight), size: size)
    }

    private static func dimeFontName(for weight: Font.Weight) -> String {
        switch weight {
        case .black, .heavy, .bold:
            return "AvenirNext-Bold"
        case .semibold:
            return "AvenirNext-DemiBold"
        case .medium:
            return "AvenirNext-Medium"
        default:
            return "AvenirNext-Regular"
        }
    }

    private static func size(for style: Font.TextStyle) -> CGFloat {
        switch style {
        case .largeTitle: return 34
        case .title: return 28
        case .title2: return 22
        case .title3: return 20
        case .headline: return 17
        case .subheadline: return 15
        case .body: return 17
        case .callout: return 16
        case .footnote: return 13
        case .caption: return 12
        case .caption2: return 11
        @unknown default: return 17
        }
    }
}
