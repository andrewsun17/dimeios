//
//  SettingsViewModel.swift
//  Dime
//

import Foundation
import Observation

@Observable
final class SettingsViewModel {

    var preferences: UserPreferences

    var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }

    // Default init — creates UserPreferences inside body to avoid Swift 6 nonisolated default-param issue
    init() {
        preferences = UserPreferences()
    }

    init(preferences: UserPreferences) {
        self.preferences = preferences
    }
}
