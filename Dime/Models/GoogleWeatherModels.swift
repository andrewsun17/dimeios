//
//  GoogleWeatherModels.swift
//  Dime
//

import Foundation

struct GoogleForecastHoursResponse: Decodable {
    let forecastHours: [GoogleForecastHour]?
    let timeZone: GoogleWeatherTimeZone?
}

struct GoogleForecastHour: Decodable {
    let interval: GoogleWeatherInterval?
    let weatherCondition: GoogleWeatherCondition?
    let temperature: GoogleWeatherTemperature?
    let relativeHumidity: Int?
}

struct GoogleForecastDaysResponse: Decodable {
    let forecastDays: [GoogleForecastDay]?
    let timeZone: GoogleWeatherTimeZone?
}

struct GoogleForecastDay: Decodable {
    let interval: GoogleWeatherInterval?
    let displayDate: GoogleWeatherDisplayDate?
    let maxTemperature: GoogleWeatherTemperature?
    let minTemperature: GoogleWeatherTemperature?
    let daytimeForecast: GoogleForecastPart?
    let nighttimeForecast: GoogleForecastPart?
}

struct GoogleForecastPart: Decodable {
    let weatherCondition: GoogleWeatherCondition?
}

struct GoogleWeatherTimeZone: Decodable {
    let id: String?
}

struct GoogleWeatherInterval: Decodable {
    let startTime: String?
    let endTime: String?
}

struct GoogleWeatherCondition: Decodable {
    let description: GoogleWeatherLocalizedText?
    let type: String?
}

struct GoogleWeatherLocalizedText: Decodable {
    let text: String?
    let languageCode: String?
}

struct GoogleWeatherTemperature: Decodable {
    let degrees: Double?
    let unit: String?
}

struct GoogleWeatherDisplayDate: Decodable {
    let year: Int?
    let month: Int?
    let day: Int?
}
