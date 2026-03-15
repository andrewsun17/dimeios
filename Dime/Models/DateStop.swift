//
//  DateStop.swift
//  Dime
//

import Foundation

struct DateStop: Identifiable, Codable, Hashable {
    var id: UUID
    var venueId: String
    var venueName: String
    var category: VibeCategory
    var subcategory: Subcategory?
    var photoURLs: [URL]
    var description: String
    var address: String
    var rating: Double
    var reviewCount: Int
    var pricePerPersonMin: Double
    var pricePerPersonMax: Double
    var websiteURL: URL?
    var alternatives: [DateStop]

    init(
        id: UUID = UUID(),
        venueId: String,
        venueName: String,
        category: VibeCategory,
        subcategory: Subcategory? = nil,
        photoURLs: [URL] = [],
        description: String,
        address: String,
        rating: Double,
        reviewCount: Int,
        pricePerPersonMin: Double,
        pricePerPersonMax: Double,
        websiteURL: URL? = nil,
        alternatives: [DateStop] = []
    ) {
        self.id = id
        self.venueId = venueId
        self.venueName = venueName
        self.category = category
        self.subcategory = subcategory
        self.photoURLs = photoURLs
        self.description = description
        self.address = address
        self.rating = rating
        self.reviewCount = reviewCount
        self.pricePerPersonMin = pricePerPersonMin
        self.pricePerPersonMax = pricePerPersonMax
        self.websiteURL = websiteURL
        self.alternatives = alternatives
    }

    var priceRangeText: String {
        "$\(Int(pricePerPersonMin))–$\(Int(pricePerPersonMax))/person"
    }

    var formattedRating: String {
        String(format: "%.1f", rating)
    }

    var reviewCountText: String {
        reviewCount >= 1000
            ? String(format: "%.1fk reviews", Double(reviewCount) / 1000)
            : "\(reviewCount) reviews"
    }
}
