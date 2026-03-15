//
//  UserPreferences.swift
//  Dime
//

import Foundation
import Observation

@Observable
final class UserPreferences {
    static let defaultHomeCity = "New York, NY"

    var homeCity: String {
        didSet { UserDefaults.standard.set(homeCity, forKey: Keys.homeCity) }
    }
    var defaultBudgetMin: Double {
        didSet { UserDefaults.standard.set(defaultBudgetMin, forKey: Keys.budgetMin) }
    }
    var defaultBudgetMax: Double {
        didSet { UserDefaults.standard.set(defaultBudgetMax, forKey: Keys.budgetMax) }
    }
    var notificationsEnabled: Bool {
        didSet { UserDefaults.standard.set(notificationsEnabled, forKey: Keys.notifications) }
    }

    init() {
        let defaults = UserDefaults.standard
        let storedHomeCity  = defaults.string(forKey: Keys.homeCity)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        homeCity            = storedHomeCity.isEmpty ? Self.defaultHomeCity : storedHomeCity
        let rawMin          = defaults.double(forKey: Keys.budgetMin)
        let rawMax          = defaults.double(forKey: Keys.budgetMax)
        defaultBudgetMin    = rawMin == 0 ? 20  : rawMin
        defaultBudgetMax    = rawMax == 0 ? 50 : rawMax
        notificationsEnabled = defaults.bool(forKey: Keys.notifications)
    }

    private enum Keys {
        static let homeCity      = "prefs.homeCity"
        static let budgetMin     = "prefs.budgetMin"
        static let budgetMax     = "prefs.budgetMax"
        static let notifications = "prefs.notifications"
    }
}
