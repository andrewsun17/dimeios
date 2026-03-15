//
//  PlacesService.swift
//  Dime
//
//  Google Places API (New) v1 — Text Search
//  Endpoint: POST https://places.googleapis.com/v1/places:searchText
//  Docs: https://developers.google.com/maps/documentation/places/web-service/text-search
//

import CoreLocation
import Foundation

// MARK: – Protocol

protocol PlacesServiceProtocol {
    func searchVenues(
        location: String,
        coordinate: CLLocationCoordinate2D?,
        categories: [VibeCategory],
        subcategories: [Subcategory],
        budget: ClosedRange<Double>,
        count: Int
    ) async throws -> [DateStop]

    func fetchPlaceCoordinate(placeId: String) async throws -> CLLocationCoordinate2D?

    func autocomplete(query: String, coordinate: CLLocationCoordinate2D?) async throws -> [PlaceAutocompleteSuggestion]
}

// MARK: – Live implementation

final class PlacesService: PlacesServiceProtocol {

    // Lazy — read at call time, not at init, to avoid Swift 6 actor-isolation crash
    private var apiKey: String { AppConfig.googlePlacesAPIKey }

    private let session: URLSession

    /// Fields requested from the API (billing is per field mask — only request what we use)
    private let fieldMask = [
        "places.id",
        "places.displayName",
        "places.formattedAddress",
        "places.rating",
        "places.userRatingCount",
        "places.priceLevel",
        "places.websiteUri",
        "places.photos.name",
        "places.editorialSummary"
    ].joined(separator: ",")

    init() {
        self.session = .shared
    }

    // MARK: – Public interface

    func searchVenues(
        location: String,
        coordinate: CLLocationCoordinate2D?,
        categories: [VibeCategory],
        subcategories: [Subcategory],
        budget: ClosedRange<Double>,
        count: Int
    ) async throws -> [DateStop] {

        guard !apiKey.isEmpty else {
            throw AppError.apiError("Google Places API key is missing.")
        }

        let queries = buildQueries(categories: categories, subcategories: subcategories, count: count)
        let levels  = budgetToPriceLevels(budget)

        // Build a tight 10 km location bias around the validated coordinate so
        // every venue search is anchored to the user's chosen city/neighbourhood.
        let bias: PlaceLocationBias? = coordinate.map { coord in
            PlaceLocationBias(circle: .init(
                center: .init(latitude: coord.latitude, longitude: coord.longitude),
                radius: 10_000   // 10 km — city-scale radius
            ))
        }

        var stops: [DateStop] = []

        // Sequential requests — avoids hammering the API for the 1-5 stops a user selects
        for query in queries {
            // When we have a coordinate, omit "in [location]" from the text query —
            // the locationBias already anchors the search geographically.
            let fullQuery = bias != nil ? query.term : "\(query.term) in \(location)"
            do {
                let stop = try await fetchStop(
                    query:       fullQuery,
                    category:    query.category,
                    subcategory: query.subcategory,
                    priceLevels: levels,
                    locationBias: bias
                )
                stops.append(stop)
            } catch {
                print("⚠️ [PlacesService] Skipping failed stop query '\(fullQuery)': \(error)")
            }
        }

        guard !stops.isEmpty else {
            throw AppError.noResults
        }
        return Array(stops.prefix(count))
    }

    // MARK: – Place Details (placeId → lat/lng)

    func fetchPlaceCoordinate(placeId: String) async throws -> CLLocationCoordinate2D? {
        guard !apiKey.isEmpty else { return nil }

        guard let url = URL(string: "https://places.googleapis.com/v1/places/\(placeId)") else {
            return nil
        }

        var request = URLRequest(url: url)
        request.setValue(apiKey,    forHTTPHeaderField: "X-Goog-Api-Key")
        request.setValue("location", forHTTPHeaderField: "X-Goog-FieldMask")

        let (data, response) = try await session.data(for: request)

        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            let errorBody = String(data: data, encoding: .utf8) ?? "(no body)"
            print("❌ [PlacesService] Place Details HTTP error: \(errorBody)")
            return nil
        }

        let decoded = try JSONDecoder().decode(PlaceDetailsResponse.self, from: data)
        guard let loc = decoded.location else { return nil }
        return CLLocationCoordinate2D(latitude: loc.latitude, longitude: loc.longitude)
    }

    // MARK: – Fetch one stop + its alternatives

    private func fetchStop(
        query: String,
        category: VibeCategory,
        subcategory: Subcategory?,
        priceLevels: [String],
        locationBias: PlaceLocationBias?
    ) async throws -> DateStop {

        // Fetch a larger pool so we can prioritize venues with richer photo sets.
        let places = try await textSearch(
            query: query,
            priceLevels: priceLevels,
            maxResults: 12,
            locationBias: locationBias
        )
        guard !places.isEmpty else { throw AppError.noResults }

        // Target: 3-5 photos per primary stop when possible.
        // Fallback: accept places with at least 1 photo before using photo-less venues.
        let main = places.first(where: { ($0.photos?.count ?? 0) >= 3 })
            ?? places.first(where: { ($0.photos?.count ?? 0) >= 1 })
            ?? places[0]

        // Keep alternatives photo-aware too, and cap list size for better UX.
        let alternativesPool = places
            .filter { $0.id != main.id }
            .sorted { lhs, rhs in
                (lhs.photos?.count ?? 0) > (rhs.photos?.count ?? 0)
            }
            .prefix(5)

        let alternatives: [DateStop] = alternativesPool.map {
            $0.toDateStop(category: category, subcategory: subcategory, apiKey: apiKey)
        }

        return main.toDateStop(
            category:     category,
            subcategory:  subcategory,
            apiKey:       apiKey,
            alternatives: alternatives
        )
    }

    // MARK: – Google Places Text Search API call

    private func textSearch(
        query: String,
        priceLevels: [String],
        maxResults: Int,
        locationBias: PlaceLocationBias?
    ) async throws -> [GooglePlace] {

        guard let url = URL(string: "https://places.googleapis.com/v1/places:searchText") else {
            throw AppError.unknown
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey,    forHTTPHeaderField: "X-Goog-Api-Key")
        request.setValue(fieldMask, forHTTPHeaderField: "X-Goog-FieldMask")

        let body = PlacesTextSearchRequest(
            textQuery:      query,
            maxResultCount: maxResults,
            minRating:      3.0,
            priceLevels:    priceLevels.isEmpty ? nil : priceLevels,
            locationBias:   locationBias
        )
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await session.data(for: request)

        guard let http = response as? HTTPURLResponse else { throw AppError.unknown }

        guard (200...299).contains(http.statusCode) else {
            let body = String(data: data, encoding: .utf8) ?? "(no body)"
            print("❌ [PlacesService] HTTP \(http.statusCode): \(body)")
            throw AppError.apiError("Google Places returned \(http.statusCode)")
        }

        let decoded = try JSONDecoder().decode(PlacesTextSearchResponse.self, from: data)
        return decoded.places ?? []
    }

    // MARK: – Autocomplete

    func autocomplete(query: String, coordinate: CLLocationCoordinate2D?) async throws -> [PlaceAutocompleteSuggestion] {
        guard !apiKey.isEmpty else {
            print("⚠️ [PlacesService] Autocomplete skipped — API key is empty")
            return []
        }
        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else { return [] }

        guard let url = URL(string: "https://places.googleapis.com/v1/places:autocomplete") else {
            throw AppError.unknown
        }

        let bias: PlaceLocationBias? = coordinate.map { coord in
            PlaceLocationBias(circle: .init(
                center: .init(latitude: coord.latitude, longitude: coord.longitude),
                radius: 200_000
            ))
        }

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue(apiKey, forHTTPHeaderField: "X-Goog-Api-Key")

        let body = PlaceAutocompleteRequest(input: query, locationBias: bias)
        urlRequest.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await session.data(for: urlRequest)

        guard let http = response as? HTTPURLResponse else {
            throw AppError.unknown
        }

        guard (200...299).contains(http.statusCode) else {
            let errorBody = String(data: data, encoding: .utf8) ?? "(no body)"
            print("❌ [PlacesService] Autocomplete HTTP \(http.statusCode): \(errorBody)")
            return []
        }

        // Decode — surface parse errors so we can diagnose response shape issues
        do {
            let decoded = try JSONDecoder().decode(PlaceAutocompleteResponse.self, from: data)
            let results = decoded.suggestions?.compactMap { $0.placePrediction } ?? []
            print("✅ [PlacesService] Autocomplete '\(query)' → \(results.count) results")
            return results
        } catch {
            let raw = String(data: data, encoding: .utf8) ?? "(unreadable)"
            print("❌ [PlacesService] Autocomplete decode error: \(error)\nRaw response: \(raw)")
            throw error
        }
    }

    // MARK: – Query building

    private struct StopQuery {
        let term: String
        let category: VibeCategory
        let subcategory: Subcategory?
    }

    /// Distributes the selected vibes + subcategories evenly across `count` stops.
    private func buildQueries(
        categories: [VibeCategory],
        subcategories: [Subcategory],
        count: Int
    ) -> [StopQuery] {

        var pool: [StopQuery] = []
        let selectedSubs = Set(subcategories)

        // Build queries in user-selected category order.
        // For each category, prefer its selected subcategory (if any), otherwise use
        // the category default term. This guarantees stop ordering follows vibe order.
        for cat in categories {
            if let selectedSub = cat.subcategories.first(where: { selectedSubs.contains($0) }) {
                pool.append(StopQuery(term: selectedSub.searchTerm, category: cat, subcategory: selectedSub))
            } else {
                pool.append(StopQuery(term: cat.defaultSearchTerm, category: cat, subcategory: nil))
            }
        }

        // Fallback
        if pool.isEmpty, let first = categories.first {
            pool = [StopQuery(term: first.defaultSearchTerm, category: first, subcategory: nil)]
        }

        // Cycle through pool to fill the requested stop count
        return (0..<count).map { i in pool[i % pool.count] }
    }

    // MARK: – Budget → Google price level filter

    /// Maps the user's dollar budget to the Google Places price level strings.
    /// Note: PRICE_LEVEL_FREE is intentionally excluded — the API rejects it with a 400.
    private func budgetToPriceLevels(_ budget: ClosedRange<Double>) -> [String] {
        var levels: [String] = []
        if budget.upperBound >= 15  { levels.append("PRICE_LEVEL_INEXPENSIVE") }
        if budget.upperBound >= 25  { levels.append("PRICE_LEVEL_MODERATE") }
        if budget.upperBound >= 50  { levels.append("PRICE_LEVEL_EXPENSIVE") }
        if budget.upperBound >= 80  { levels.append("PRICE_LEVEL_VERY_EXPENSIVE") }
        // If budget is below $15 or levels is empty, send nil (no price filter) so results still come back
        return levels
    }
}

// MARK: – Mock (Previews & unit tests)

final class MockPlacesService: PlacesServiceProtocol {
    var shouldFail = false
    var delay: Duration = .milliseconds(400)

    func searchVenues(
        location: String,
        coordinate: CLLocationCoordinate2D?,
        categories: [VibeCategory],
        subcategories: [Subcategory],
        budget: ClosedRange<Double>,
        count: Int
    ) async throws -> [DateStop] {
        try await Task.sleep(for: delay)
        if shouldFail { throw AppError.noResults }
        return Array(MockData.stops.prefix(count))
    }

    func fetchPlaceCoordinate(placeId: String) async throws -> CLLocationCoordinate2D? {
        return nil
    }

    func autocomplete(query: String, coordinate: CLLocationCoordinate2D?) async throws -> [PlaceAutocompleteSuggestion] {
        return []
    }
}
