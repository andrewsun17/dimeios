//
//  GooglePlacesModels.swift
//  Dime
//
//  Codable models for the Google Places API (New) v1
//  Docs: https://developers.google.com/maps/documentation/places/web-service/text-search
//

import Foundation

// MARK: – Autocomplete request / response

struct PlaceAutocompleteRequest: Encodable {
    let input: String
    let locationBias: PlaceLocationBias?

    private enum CodingKeys: String, CodingKey {
        case input, locationBias
    }

    // Custom encoder so nil locationBias is omitted entirely from the JSON body
    // rather than being sent as `"locationBias": null` which some Google endpoints reject.
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(input, forKey: .input)
        try container.encodeIfPresent(locationBias, forKey: .locationBias)
    }
}

/// Encodes the `locationBias.circle` shape accepted by the Places Autocomplete API.
struct PlaceLocationBias: Encodable {
    let circle: Circle

    struct Circle: Encodable {
        let center: LatLng
        /// Radius in metres — 200 km keeps the whole metro area in scope.
        let radius: Double

        struct LatLng: Encodable {
            let latitude: Double
            let longitude: Double
        }
    }
}

struct PlaceAutocompleteResponse: Decodable {
    let suggestions: [PlaceAutocompleteSuggestionWrapper]?
}

struct PlaceAutocompleteSuggestionWrapper: Decodable {
    let placePrediction: PlaceAutocompleteSuggestion?
}

struct PlaceAutocompleteSuggestion: Decodable, Identifiable {
    let placeId: String
    let text: GoogleLocalizedText?
    let structuredFormat: PlaceStructuredFormat?

    var id: String { placeId }
    var displayText: String { text?.text ?? "" }
    var mainText: String { structuredFormat?.mainText?.text ?? displayText }
    var secondaryText: String { structuredFormat?.secondaryText?.text ?? "" }
}

struct PlaceStructuredFormat: Decodable {
    let mainText: GoogleLocalizedText?
    let secondaryText: GoogleLocalizedText?
}

// MARK: – Place Details response (used to resolve a placeId → lat/lng)

struct PlaceDetailsResponse: Decodable {
    let location: PlaceLatLng?
}

struct PlaceLatLng: Decodable {
    let latitude: Double
    let longitude: Double
}

// MARK: – Text Search request / response

struct PlacesTextSearchRequest: Encodable {
    let textQuery: String
    let maxResultCount: Int
    let minRating: Double
    let priceLevels: [String]?
    /// When set, Google ranks results near this coordinate above distant matches.
    let locationBias: PlaceLocationBias?
}

// MARK: – Response

struct PlacesTextSearchResponse: Decodable {
    let places: [GooglePlace]?
}

struct GooglePlace: Decodable {
    let id: String
    let displayName: GoogleLocalizedText?
    let formattedAddress: String?
    let rating: Double?
    let userRatingCount: Int?
    let priceLevel: String?
    let websiteUri: String?
    let photos: [GooglePlacePhoto]?
    let editorialSummary: GoogleLocalizedText?
}

struct GoogleLocalizedText: Decodable {
    let text: String
}

struct GooglePlacePhoto: Decodable {
    /// Full resource name, e.g. "places/ChIJ.../photos/AUacShh..."
    let name: String
}

// MARK: – Helpers

extension GooglePlace {

    /// Maps Google's price level string to a per-person dollar range estimate.
    var estimatedPriceRange: (min: Double, max: Double) {
        switch priceLevel {
        case "PRICE_LEVEL_FREE":           return (0,  0)
        case "PRICE_LEVEL_INEXPENSIVE":    return (8,  20)
        case "PRICE_LEVEL_MODERATE":       return (20, 45)
        case "PRICE_LEVEL_EXPENSIVE":      return (45, 80)
        case "PRICE_LEVEL_VERY_EXPENSIVE": return (80, 150)
        default:                           return (15, 40)
        }
    }

    /// Converts this API result into our app's DateStop model.
    func toDateStop(
        category: VibeCategory,
        subcategory: Subcategory?,
        apiKey: String,
        alternatives: [DateStop] = []
    ) -> DateStop {
        let range = estimatedPriceRange

        // Build photo URLs using the Places media endpoint.
        // skipHttpRedirect=true → API returns 302 → URLSession/AsyncImage follows to the image.
        let photoURLs: [URL] = (photos ?? []).prefix(4).compactMap { photo in
            URL(string: "https://places.googleapis.com/v1/\(photo.name)/media?maxWidthPx=800&key=\(apiKey)&skipHttpRedirect=true")
        }

        return DateStop(
            venueId:           id,
            venueName:         displayName?.text ?? "Unnamed Venue",
            category:          category,
            subcategory:       subcategory,
            photoURLs:         photoURLs,
            description:       editorialSummary?.text ?? "",
            address:           formattedAddress ?? "",
            rating:            rating ?? 0,
            reviewCount:       userRatingCount ?? 0,
            pricePerPersonMin: range.min,
            pricePerPersonMax: range.max,
            websiteURL:        websiteUri.flatMap { URL(string: $0) },
            alternatives:      alternatives
        )
    }
}
