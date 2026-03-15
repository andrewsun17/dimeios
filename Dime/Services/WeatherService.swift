//
//  WeatherService.swift
//  Dime
//
//  Live weather via Google Weather API.
//

import CoreLocation
import Foundation

protocol WeatherServiceProtocol {
    func fetchWeather(for coordinate: CLLocationCoordinate2D, on date: Date) async throws -> WeatherInfo
}

// MARK: – Live (Google Weather API)

final class WeatherService: WeatherServiceProtocol {
    private let session: URLSession
    private var apiKey: String { AppConfig.googleWeatherAPIKey }

    init() {
        self.session = .shared
    }

    func fetchWeather(for coordinate: CLLocationCoordinate2D, on date: Date) async throws -> WeatherInfo {
        guard !apiKey.isEmpty else {
            throw AppError.apiError("Google Weather API key is missing.")
        }

        let lat = coordinate.latitude
        let lng = coordinate.longitude

        async let hoursResponse = fetchHours(latitude: lat, longitude: lng)
        async let daysResponse = fetchDays(latitude: lat, longitude: lng)
        let (hours, days) = try await (hoursResponse, daysResponse)

        guard let forecastHours = hours.forecastHours, !forecastHours.isEmpty else {
            throw AppError.apiError("Google Weather returned no hourly forecast.")
        }

        let targetDate = date
        let nearestHour = forecastHours.min { lhs, rhs in
            abs(dateForHour(lhs).timeIntervalSince(targetDate)) < abs(dateForHour(rhs).timeIntervalSince(targetDate))
        }
        guard let nearestHour else {
            throw AppError.apiError("Google Weather returned no matching hourly forecast.")
        }

        let zone = resolvedTimeZone(hours: hours, days: days)
        let highLow = dayRange(for: targetDate, from: days, timeZone: zone)

        let hourTemp = nearestHour.temperature?.degrees ?? 0
        let highF = highLow?.max ?? hourTemp
        let lowF = highLow?.min ?? hourTemp
        let humidity = max(0, min(100, nearestHour.relativeHumidity ?? 0))
        let conditionText = nearestHour.weatherCondition?.description?.text
            ?? readableCondition(from: nearestHour.weatherCondition?.type)
        let iconType = nearestHour.weatherCondition?.type ?? ""

        return WeatherInfo(
            condition: conditionText,
            sfSymbol: sfSymbol(for: iconType),
            tempHighF: highF,
            tempLowF: lowF,
            humidity: humidity
        )
    }

    private func fetchHours(latitude: Double, longitude: Double) async throws -> GoogleForecastHoursResponse {
        let urlString =
            "https://weather.googleapis.com/v1/forecast/hours:lookup" +
            "?key=\(apiKey)" +
            "&location.latitude=\(latitude)" +
            "&location.longitude=\(longitude)" +
            "&hours=120" +
            "&unitsSystem=IMPERIAL" +
            "&languageCode=en"
        guard let url = URL(string: urlString) else {
            throw AppError.unknown
        }
        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse else { throw AppError.unknown }
        guard (200...299).contains(http.statusCode) else {
            let body = String(data: data, encoding: .utf8) ?? "(no body)"
            throw AppError.apiError("Google Weather hourly HTTP \(http.statusCode): \(body)")
        }
        do {
            return try JSONDecoder().decode(GoogleForecastHoursResponse.self, from: data)
        } catch {
            throw AppError.decodingError
        }
    }

    private func fetchDays(latitude: Double, longitude: Double) async throws -> GoogleForecastDaysResponse {
        let urlString =
            "https://weather.googleapis.com/v1/forecast/days:lookup" +
            "?key=\(apiKey)" +
            "&location.latitude=\(latitude)" +
            "&location.longitude=\(longitude)" +
            "&days=10" +
            "&unitsSystem=IMPERIAL" +
            "&languageCode=en"
        guard let url = URL(string: urlString) else {
            throw AppError.unknown
        }
        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse else { throw AppError.unknown }
        guard (200...299).contains(http.statusCode) else {
            let body = String(data: data, encoding: .utf8) ?? "(no body)"
            throw AppError.apiError("Google Weather daily HTTP \(http.statusCode): \(body)")
        }
        do {
            return try JSONDecoder().decode(GoogleForecastDaysResponse.self, from: data)
        } catch {
            throw AppError.decodingError
        }
    }

    private func resolvedTimeZone(hours: GoogleForecastHoursResponse, days: GoogleForecastDaysResponse) -> TimeZone {
        let identifier = hours.timeZone?.id ?? days.timeZone?.id
        return identifier.flatMap(TimeZone.init(identifier:)) ?? .current
    }

    private func dateForHour(_ hour: GoogleForecastHour) -> Date {
        guard
            let raw = hour.interval?.startTime,
            let parsed = ISO8601DateFormatter().date(from: raw)
        else {
            return .distantFuture
        }
        return parsed
    }

    private func dayRange(
        for targetDate: Date,
        from days: GoogleForecastDaysResponse,
        timeZone: TimeZone
    ) -> (min: Double, max: Double)? {
        guard let forecastDays = days.forecastDays, !forecastDays.isEmpty else { return nil }

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let target = calendar.dateComponents([.year, .month, .day], from: targetDate)

        for day in forecastDays {
            if let display = day.displayDate,
               display.year == target.year,
               display.month == target.month,
               display.day == target.day,
               let max = day.maxTemperature?.degrees,
               let min = day.minTemperature?.degrees {
                return (min: min, max: max)
            }
        }
        return nil
    }

    private func readableCondition(from rawType: String?) -> String {
        let raw = rawType ?? "UNKNOWN"
        let spaced = raw.replacingOccurrences(
            of: "([A-Z])",
            with: " $1",
            options: .regularExpression
        )
        return spaced
            .replacingOccurrences(of: "_", with: " ")
            .capitalized
    }

    private func sfSymbol(for conditionType: String) -> String {
        switch conditionType {
        case let t where t.contains("THUNDER"):
            return "cloud.bolt.rain.fill"
        case let t where t.contains("SNOW"), let t where t.contains("SLEET"), let t where t.contains("ICE"):
            return "cloud.snow.fill"
        case let t where t.contains("RAIN"), let t where t.contains("DRIZZLE"), let t where t.contains("SHOWERS"):
            return "cloud.rain.fill"
        case let t where t.contains("FOG"), let t where t.contains("HAZE"), let t where t.contains("SMOKE"):
            return "cloud.fog.fill"
        case let t where t.contains("WIND"):
            return "wind"
        case let t where t.contains("CLEAR"), let t where t.contains("SUNNY"):
            return "sun.max.fill"
        case let t where t.contains("CLOUD"), let t where t.contains("OVERCAST"):
            return "cloud.fill"
        default:
            return "cloud.sun.fill"
        }
    }
}

// MARK: – Mock

final class MockWeatherService: WeatherServiceProtocol {
    var weather: WeatherInfo = MockData.weather

    func fetchWeather(for coordinate: CLLocationCoordinate2D, on date: Date) async throws -> WeatherInfo {
        weather
    }
}
