//
//  MockData.swift
//  Dime
//

import Foundation

enum MockData {

    // MARK: – Weather

    static let weather = WeatherInfo(
        condition: "Partly Cloudy",
        sfSymbol: "cloud.sun.fill",
        tempHighF: 72,
        tempLowF: 58,
        humidity: 45
    )

    static let weatherRainy = WeatherInfo(
        condition: "Light Rain",
        sfSymbol: "cloud.drizzle.fill",
        tempHighF: 61,
        tempLowF: 52,
        humidity: 80
    )

    // MARK: – Alternative stops (flat, no nested alternatives)

    static let alt_ramen = DateStop(
        venueId: "alt_ramen",
        venueName: "Ramen Tatsu-Ya",
        category: .food,
        subcategory: .japanese,
        description: "Beloved ramen shop known for rich, complex broths and perfectly chewy noodles.",
        address: "8557 Research Blvd, Austin, TX",
        rating: 4.7,
        reviewCount: 1340,
        pricePerPersonMin: 18,
        pricePerPersonMax: 30
    )

    static let alt_uchi = DateStop(
        venueId: "alt_uchi",
        venueName: "Uchi",
        category: .food,
        subcategory: .japanese,
        description: "James Beard Award-winning Japanese restaurant with creative seasonal small plates.",
        address: "801 S Lamar Blvd, Austin, TX",
        rating: 4.8,
        reviewCount: 2200,
        pricePerPersonMin: 60,
        pricePerPersonMax: 100,
        websiteURL: URL(string: "https://uchirestaurants.com")
    )

    static let alt_epoch = DateStop(
        venueId: "alt_epoch",
        venueName: "Epoch Coffee",
        category: .cafeAndDessert,
        subcategory: .coffee,
        description: "24/7 coffee house with a laid-back vibe, ample seating and occasional live music.",
        address: "221 W N Loop Blvd, Austin, TX",
        rating: 4.4,
        reviewCount: 870,
        pricePerPersonMin: 6,
        pricePerPersonMax: 14
    )

    static let alt_museum = DateStop(
        venueId: "alt_museum",
        venueName: "Blanton Museum of Art",
        category: .museum,
        description: "The largest university art museum in the US, free on Thursdays.",
        address: "200 E MLK Jr Blvd, Austin, TX",
        rating: 4.6,
        reviewCount: 3100,
        pricePerPersonMin: 0,
        pricePerPersonMax: 12,
        websiteURL: URL(string: "https://blantonmuseum.org")
    )

    // MARK: – Primary stops

    static let stops: [DateStop] = [
        DateStop(
            venueId: "loro",
            venueName: "Loro Asian Smokehouse",
            category: .food,
            subcategory: .american,
            description: "A collaboration between Uchi's Tyson Cole and BBQ legend Aaron Franklin. Smoked meats meet Asian flavours in a lively, plant-filled space with a great outdoor patio.",
            address: "2115 S Lamar Blvd, Austin, TX 78704",
            rating: 4.6,
            reviewCount: 3120,
            pricePerPersonMin: 25,
            pricePerPersonMax: 45,
            websiteURL: URL(string: "https://www.loroeats.com"),
            alternatives: [alt_ramen, alt_uchi]
        ),
        DateStop(
            venueId: "violet_crown",
            venueName: "Violet Crown Cinema",
            category: .activity,
            subcategory: .cinema,
            description: "Boutique cinema with plush reclining seats, craft cocktails and an exceptional indie film lineup. Reserve seats in advance — it fills up fast on weekends.",
            address: "434 W 2nd St, Austin, TX 78701",
            rating: 4.5,
            reviewCount: 891,
            pricePerPersonMin: 14,
            pricePerPersonMax: 22,
            websiteURL: URL(string: "https://www.violetcrowncinema.com"),
            alternatives: [alt_museum]
        ),
        DateStop(
            venueId: "boba_connoisseur",
            venueName: "Boba Connoisseur",
            category: .cafeAndDessert,
            subcategory: .boba,
            description: "Artisanal boba tea shop with fresh-brewed loose-leaf teas and creative seasonal specials. The taro milk tea with honey boba is a must-order.",
            address: "2809 San Jacinto Blvd, Austin, TX 78705",
            rating: 4.7,
            reviewCount: 542,
            pricePerPersonMin: 7,
            pricePerPersonMax: 12,
            alternatives: [alt_epoch]
        )
    ]

    // MARK: – Sample plans

    static let plan = DatePlan(
        date: Calendar.current.date(byAdding: .day, value: 3, to: Date()) ?? Date(),
        location: "Austin, TX",
        budgetMin: 40,
        budgetMax: 100,
        stops: stops,
        weatherInfo: weather
    )

    static let savedPlans: [DatePlan] = [
        plan,
        DatePlan(
            date: Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date(),
            location: "New York, NY",
            budgetMin: 60,
            budgetMax: 150,
            stops: Array(stops.prefix(2)),
            weatherInfo: WeatherInfo(
                condition: "Sunny",
                sfSymbol: "sun.max.fill",
                tempHighF: 68,
                tempLowF: 52,
                humidity: 35
            )
        ),
        DatePlan(
            date: Calendar.current.date(byAdding: .day, value: -14, to: Date()) ?? Date(),
            location: "Los Angeles, CA",
            budgetMin: 30,
            budgetMax: 80,
            stops: Array(stops.suffix(1)),
            weatherInfo: WeatherInfo(
                condition: "Sunny",
                sfSymbol: "sun.max.fill",
                tempHighF: 82,
                tempLowF: 65,
                humidity: 20
            )
        )
    ]
}
