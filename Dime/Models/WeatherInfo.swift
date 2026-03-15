//
//  WeatherInfo.swift
//  Dime
//

import Foundation

struct WeatherInfo: Codable, Hashable {
    var condition: String
    var sfSymbol: String
    var tempHighF: Double
    var tempLowF: Double
    var humidity: Int

    var tempRangeText: String {
        "\(Int(tempLowF))°–\(Int(tempHighF))°F"
    }
}
