//
//  AppConfig.swift
//  Dime
//
//  Reads API keys from Secrets.plist bundled with the app.
//  Secrets.plist is listed in .gitignore — never commit it.
//

import Foundation

enum AppConfig {

    // MARK: – Keys

    static let googlePlacesAPIKey: String = value(for: "GOOGLE_PLACES_API_KEY")
    static let googleWeatherAPIKey: String = {
        let dedicatedKey = optionalValue(for: "GOOGLE_WEATHER_API_KEY") ?? ""
        return dedicatedKey.isEmpty ? googlePlacesAPIKey : dedicatedKey
    }()

    // MARK: – Private

    /// Lazily loads Secrets.plist from the app bundle the first time it is accessed.
    private static let secrets: [String: Any] = {
        guard
            let url  = Bundle.main.url(forResource: "Secrets", withExtension: "plist"),
            let dict = NSDictionary(contentsOf: url) as? [String: Any]
        else {
            print("⚠️  [AppConfig] Secrets.plist not found in bundle.")
            return [:]
        }
        return dict
    }()

    private static func value(for key: String) -> String {
        guard
            let raw = secrets[key] as? String,
            !raw.isEmpty
        else {
            print("⚠️  [AppConfig] '\(key)' missing from Secrets.plist.")
            return ""
        }
        return raw
    }

    private static func optionalValue(for key: String) -> String? {
        guard
            let raw = secrets[key] as? String,
            !raw.isEmpty
        else {
            return nil
        }
        return raw
    }
}
