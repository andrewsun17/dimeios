//
//  DatePlan.swift
//  Dime
//

import Foundation

struct DatePlan: Identifiable, Codable, Hashable {
    var id: UUID
    var date: Date
    var location: String
    var budgetMin: Double
    var budgetMax: Double
    var stops: [DateStop]
    var weatherInfo: WeatherInfo?
    var savedAt: Date

    init(
        id: UUID = UUID(),
        date: Date,
        location: String,
        budgetMin: Double,
        budgetMax: Double,
        stops: [DateStop],
        weatherInfo: WeatherInfo? = nil,
        savedAt: Date = Date()
    ) {
        self.id = id
        self.date = date
        self.location = location
        self.budgetMin = budgetMin
        self.budgetMax = budgetMax
        self.stops = stops
        self.weatherInfo = weatherInfo
        self.savedAt = savedAt
    }

    var totalCostMin: Double { stops.reduce(0) { $0 + $1.pricePerPersonMin } }
    var totalCostMax: Double { stops.reduce(0) { $0 + $1.pricePerPersonMax } }

    var totalCostText: String {
        "$\(Int(totalCostMin))–$\(Int(totalCostMax)) est."
    }

    var firstPhotoURL: URL? { stops.first?.photoURLs.first }
}
