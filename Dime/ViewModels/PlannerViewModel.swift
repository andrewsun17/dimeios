//
//  PlannerViewModel.swift
//  Dime
//

import CoreLocation
import Foundation
import MapKit
import Observation

@Observable
final class PlannerViewModel {

    // MARK: – Form inputs
    var date: Date           = Date()
    var location: String     = ""
    var budgetMin: Double    = 20
    var budgetMax: Double    = 50
    var numberOfStops: Int   = 2 {
        didSet {
            // Keep vibe selection count aligned with stop count.
            enforceVibeLimitForStops()
        }
    }
    var selectedVibes: Set<VibeCategory>        = []
    var selectedVibeOrder: [VibeCategory]       = []
    var selectedSubcategories: Set<Subcategory> = []

    // MARK: – Location autocomplete
    var locationSuggestions: [PlaceAutocompleteSuggestion] = []
    var showLocationSuggestions: Bool = false

    // MARK: – Validated location
    var isLocationValidated: Bool = false
    /// Tracks the text that was most recently set via suggestion selection
    /// so the autocomplete task can skip invalidation for that specific string.
    @ObservationIgnored private var lastValidatedText: String = ""
    /// The lat/lng resolved for the validated place — used to bias venue searches.
    @ObservationIgnored private var selectedPlaceCoordinate: CLLocationCoordinate2D?
    /// The selected placeId from autocomplete (used to resolve coordinate if needed).
    @ObservationIgnored private var selectedPlaceId: String?

    // MARK: – State
    var isLoading: Bool          = false
    var errorMessage: String?
    var generatedPlan: DatePlan?
    var showResults: Bool        = false

    // MARK: – Dependencies
    private let placesService: PlacesServiceProtocol
    private let weatherService: WeatherServiceProtocol
    // Default init — creates live services inside the body (avoids Swift 6 nonisolated default-param issue)
    init() {
        placesService   = PlacesService()
        weatherService  = WeatherService()
        let key = AppConfig.googlePlacesAPIKey
        print("🔑 [AppConfig] Places API key loaded: \(key.isEmpty ? "❌ EMPTY" : "✅ \(key.prefix(8))...")")
    }

    // Injection init for previews / tests
    init(placesService: PlacesServiceProtocol, weatherService: WeatherServiceProtocol) {
        self.placesService   = placesService
        self.weatherService  = weatherService
    }

    // MARK: – Computed

    var availableSubcategories: [Subcategory] {
        var seen = Set<Subcategory>()
        return selectedVibeOrder
            .flatMap { $0.subcategories }
            .filter { seen.insert($0).inserted }
    }

    var formIsValid: Bool {
        isLocationValidated && selectedVibes.count == numberOfStops
    }

    var budgetLabel: String {
        let min    = Int(budgetMin)
        let max    = Int(budgetMax)
        let maxStr = max >= Int(Constants.Budget.maximum) ? "$200+" : "$\(max)"
        return "$\(min) – \(maxStr)"
    }

    // MARK: – Actions

    func toggleVibe(_ vibe: VibeCategory) {
        enforceVibeLimitForStops()
        if selectedVibes.contains(vibe) {
            selectedVibes.remove(vibe)
            selectedVibeOrder.removeAll { $0 == vibe }
            vibe.subcategories.forEach { selectedSubcategories.remove($0) }
        } else {
            // Do not allow selecting more categories than stops.
            guard selectedVibes.count < numberOfStops else { return }
            selectedVibes.insert(vibe)
            selectedVibeOrder.append(vibe)
        }
    }

    func selectionOrder(for vibe: VibeCategory) -> Int? {
        guard let idx = selectedVibeOrder.firstIndex(of: vibe) else { return nil }
        return idx + 1
    }

    func toggleSubcategory(_ sub: Subcategory) {
        if selectedSubcategories.contains(sub) {
            selectedSubcategories.remove(sub)
        } else {
            // Single-select per vibe group: clear only siblings from the same parent category
            if let parent = selectedVibeOrder.first(where: { $0.subcategories.contains(sub) }) {
                parent.subcategories.forEach { selectedSubcategories.remove($0) }
            }
            selectedSubcategories.insert(sub)
        }
    }

    /// Called from `.task(id: viewModel.location)` in the view.
    /// The task modifier automatically cancels and restarts whenever `location`
    /// changes, providing built-in debounce with no manual Task management.
    func triggerLocationAutocomplete(_ text: String) async {
        // Text was set by a suggestion selection — leave validation intact,
        // don't show the dropdown again for the same string.
        if text == lastValidatedText { return }

        // User typed freely → clear any previous validated state
        isLocationValidated = false
        lastValidatedText = ""
        selectedPlaceCoordinate = nil
        selectedPlaceId = nil

        guard !text.trimmingCharacters(in: .whitespaces).isEmpty else {
            locationSuggestions = []
            showLocationSuggestions = false
            return
        }

        // 300 ms debounce — the .task(id:) modifier cancels this automatically
        // when the user types the next character before the sleep completes.
        try? await Task.sleep(for: .milliseconds(300))
        guard !Task.isCancelled else { return }

        let results: [PlaceAutocompleteSuggestion]
        do {
            results = try await placesService.autocomplete(query: text, coordinate: nil)
        } catch {
            print("❌ [PlannerViewModel] Autocomplete error for '\(text)': \(error)")
            results = []
        }
        guard !Task.isCancelled else { return }

        locationSuggestions = results
        showLocationSuggestions = !results.isEmpty
    }

    /// Called when the user taps a suggestion row.
    func selectLocationSuggestion(_ suggestion: PlaceAutocompleteSuggestion) {
        let name = suggestion.mainText.isEmpty ? suggestion.displayText : suggestion.mainText
        // Set lastValidatedText BEFORE updating location so the triggered
        // autocomplete task sees it and exits early.
        lastValidatedText   = name
        location            = name
        isLocationValidated = true
        selectedPlaceId     = suggestion.placeId
        locationSuggestions = []
        showLocationSuggestions = false

        // Resolve the place's lat/lng in the background (non-blocking)
        let placeId = suggestion.placeId
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.selectedPlaceCoordinate = try? await self.placesService.fetchPlaceCoordinate(placeId: placeId)
        }
    }

    /// Hides the suggestions dropdown (e.g. when the field loses focus).
    func dismissLocationSuggestions() {
        showLocationSuggestions = false
    }

    func generatePlan() async {
        enforceVibeLimitForStops()
        guard formIsValid else {
            if location.trimmingCharacters(in: .whitespaces).isEmpty {
                errorMessage = "Please enter a starting location."
            } else if !isLocationValidated {
                errorMessage = "Select a location from the suggestions to continue."
            } else if selectedVibes.count != numberOfStops {
                errorMessage = "Choose exactly \(numberOfStops) vibe categor\(numberOfStops == 1 ? "y" : "ies")."
            } else {
                errorMessage = "Please complete your selections."
            }
            return
        }

        isLoading    = true
        errorMessage = nil

        do {
            let weatherCoordinate = await resolveWeatherCoordinate()

            async let stopsTask = placesService.searchVenues(
                location:      location,
                coordinate:    selectedPlaceCoordinate,
                categories:    selectedVibeOrder,
                subcategories: Array(selectedSubcategories),
                budget:        budgetMin...budgetMax,
                count:         numberOfStops
            )
            let weather: WeatherInfo?
            if let weatherCoordinate {
                do {
                    weather = try await weatherService.fetchWeather(for: weatherCoordinate, on: date)
                } catch {
                    print("⚠️ [PlannerViewModel] Live Google weather fetch failed: \(error)")
                    weather = nil
                }
            } else {
                print("⚠️ [PlannerViewModel] Skipping weather: could not resolve coordinate for '\(location)'")
                weather = nil
            }
            let stops = try await stopsTask

            generatedPlan = DatePlan(
                date:      date,
                location:  location,
                budgetMin: budgetMin,
                budgetMax: budgetMax,
                stops:     stops,
                weatherInfo: weather
            )
            showResults = true
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func clearForm() {
        date                    = Date()
        location                = ""
        isLocationValidated     = false
        selectedPlaceCoordinate = nil
        selectedPlaceId         = nil
        budgetMin               = 20
        budgetMax               = 50
        numberOfStops           = 2
        selectedVibes.removeAll()
        selectedVibeOrder.removeAll()
        selectedSubcategories.removeAll()
        errorMessage  = nil
        generatedPlan = nil
        showResults   = false
    }

    // MARK: – Helpers

    private func resolveWeatherCoordinate() async -> CLLocationCoordinate2D? {
        if let selectedPlaceCoordinate {
            return selectedPlaceCoordinate
        }

        if let selectedPlaceId,
           let resolved = try? await placesService.fetchPlaceCoordinate(placeId: selectedPlaceId) {
            selectedPlaceCoordinate = resolved
            return resolved
        }

        // Last fallback: geocode the validated location text.
        return await geocodeAddress(location)
    }

    private func geocodeAddress(_ address: String) async -> CLLocationCoordinate2D? {
        let trimmed = address.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = trimmed
        request.resultTypes = .address

        do {
            let response = try await MKLocalSearch(request: request).start()
            return response.mapItems.first?.placemark.coordinate
        } catch {
            return nil
        }
    }

    func enforceVibeLimitForStops() {
        guard selectedVibeOrder.count > numberOfStops else { return }
        let removed = Array(selectedVibeOrder.dropFirst(numberOfStops))
        selectedVibeOrder = Array(selectedVibeOrder.prefix(numberOfStops))
        for vibe in removed {
            selectedVibes.remove(vibe)
            vibe.subcategories.forEach { selectedSubcategories.remove($0) }
        }
    }
}
