//
//  AppError.swift
//  Dime
//

import Foundation

enum AppError: LocalizedError {
    case noInternet
    case noResults
    case apiError(String)
    case decodingError
    case unknown

    var errorDescription: String? {
        switch self {
        case .noInternet:        return "No internet connection. Please check your network."
        case .noResults:         return "No spots found. Try adjusting your filters or budget."
        case .apiError(let msg): return msg
        case .decodingError:     return "Something went wrong processing the data."
        case .unknown:           return "An unexpected error occurred. Please try again."
        }
    }

    var sfSymbol: String {
        switch self {
        case .noInternet:  return "wifi.slash"
        case .noResults:   return "mappin.slash"
        case .apiError:    return "exclamationmark.triangle"
        case .decodingError, .unknown: return "exclamationmark.circle"
        }
    }
}
