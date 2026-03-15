//
//  VibeCategory.swift
//  Dime
//

import Foundation

enum VibeCategory: String, CaseIterable, Codable, Hashable {
    case food           = "Food"
    case nightlife      = "Nightlife"
    case activity       = "Activity"
    case cafeAndDessert = "Cafe & Dessert"
    case museum         = "Museum"
    case park           = "Park"
    case music          = "Music"
    case shopping       = "Shopping"
    case sightseeing    = "Sightseeing"

    var icon: String {
        switch self {
        case .food:           return "fork.knife"
        case .nightlife:      return "moon.stars.fill"
        case .activity:       return "figure.run"
        case .cafeAndDessert: return "cup.and.saucer.fill"
        case .museum:         return "building.columns.fill"
        case .park:           return "leaf.fill"
        case .music:          return "music.note"
        case .shopping:       return "bag.fill"
        case .sightseeing:    return "binoculars.fill"
        }
    }

    /// The Google Places text query used when no subcategory is selected.
    var defaultSearchTerm: String {
        switch self {
        case .food:           return "restaurant"
        case .nightlife:      return "bar nightclub lounge"
        case .activity:       return "fun activity entertainment"
        case .cafeAndDessert: return "cafe coffee shop dessert"
        case .museum:         return "museum"
        case .park:           return "park garden outdoor"
        case .music:          return "live music venue"
        case .shopping:       return "shopping boutique store"
        case .sightseeing:    return "tourist attraction landmark"
        }
    }

    var subcategories: [Subcategory] {
        switch self {
        case .food:
            return [.italian, .mexican, .japanese, .chinese, .thai, .korean,
                    .mediterranean, .indian, .french, .american, .pizza,
                    .seafood, .steakhouse, .vegan, .middleEastern, .southern]
        case .nightlife:
            return [.karaoke, .bowling, .arcade, .jazzBar, .liveMusic,
                    .comedyClub, .rooftopBar, .speakeasy]
        case .activity:
            return [.bowling, .arcade, .karaoke, .escapeRoom, .miniGolf,
                    .cinema, .spa, .pottery, .painting, .zoo, .aquarium,
                    .rockClimbing, .iceSkatng]
        case .cafeAndDessert:
            return [.coffee, .matcha, .tea, .bakery, .iceCream, .donuts,
                    .cookies, .gelato, .boba]
        case .museum:
            return [.artMuseum, .historyMuseum, .scienceMuseum,
                    .naturalHistory, .photographyMuseum, .childrensMuseum]
        case .park:
            return [.cityPark, .botanicalGarden, .hikingTrail, .beach,
                    .waterfront, .rooftop]
        case .music:
            return [.liveMusic, .jazzBar, .broadway, .concert,
                    .openMic, .comedyClub]
        case .shopping:
            return [.vintage, .thrift, .boutique, .markets, .bookstore,
                    .recordShop, .artGallery, .antique]
        case .sightseeing:
            return [.landmark, .scenicView, .architecture, .neighborhoodWalk,
                    .streetArt, .historicalSite, .rooftopView]
        }
    }
}

enum Subcategory: String, CaseIterable, Codable, Hashable {

    // MARK: Food
    case italian        = "Italian"
    case mexican        = "Mexican"
    case japanese       = "Japanese"
    case chinese        = "Chinese"
    case thai           = "Thai"
    case korean         = "Korean"
    case mediterranean  = "Mediterranean"
    case indian         = "Indian"
    case french         = "French"
    case american       = "American"
    case pizza          = "Pizza"
    case seafood        = "Seafood"
    case steakhouse     = "Steakhouse"
    case vegan          = "Vegan"
    case middleEastern  = "Middle Eastern"
    case southern       = "Southern"

    // MARK: Activities
    case zoo            = "Zoo"
    case aquarium       = "Aquarium"
    case bowling        = "Bowling"
    case arcade         = "Arcade"
    case karaoke        = "Karaoke"
    case escapeRoom     = "Escape Room"
    case miniGolf       = "Mini Golf"
    case broadway       = "Broadway"
    case cinema         = "Cinema"
    case spa            = "Spa"
    case pottery        = "Pottery"
    case painting       = "Painting"
    case rockClimbing   = "Rock Climbing"
    case iceSkatng      = "Ice Skating"

    // MARK: Cafe & Dessert
    case coffee         = "Coffee"
    case matcha         = "Matcha"
    case tea            = "Tea"
    case bakery         = "Bakery"
    case iceCream       = "Ice Cream"
    case donuts         = "Donuts"
    case cookies        = "Cookies"
    case gelato         = "Gelato"
    case boba           = "Boba"

    // MARK: Nightlife
    case jazzBar        = "Jazz Bar"
    case liveMusic      = "Live Music"
    case comedyClub     = "Comedy Club"
    case rooftopBar     = "Rooftop Bar"
    case speakeasy      = "Speakeasy"

    // MARK: Museum
    case artMuseum          = "Art Museum"
    case historyMuseum      = "History Museum"
    case scienceMuseum      = "Science Museum"
    case naturalHistory     = "Natural History"
    case photographyMuseum  = "Photography"
    case childrensMuseum    = "Children's Museum"

    // MARK: Park
    case cityPark           = "City Park"
    case botanicalGarden    = "Botanical Garden"
    case hikingTrail        = "Hiking Trail"
    case beach              = "Beach"
    case waterfront         = "Waterfront"
    case rooftop            = "Rooftop"

    // MARK: Shopping
    case vintage        = "Vintage"
    case thrift         = "Thrift"
    case boutique       = "Boutique"
    case markets        = "Markets"
    case bookstore      = "Bookstore"
    case recordShop     = "Record Shop"
    case artGallery     = "Art Gallery"
    case antique        = "Antique"

    // MARK: Sightseeing
    case landmark           = "Landmark"
    case scenicView         = "Scenic View"
    case architecture       = "Architecture"
    case neighborhoodWalk   = "Neighborhood Walk"
    case streetArt          = "Street Art"
    case historicalSite     = "Historical Site"
    case rooftopView        = "Rooftop View"
    case concert            = "Concert"
    case openMic            = "Open Mic"

    /// The search phrase passed to the Google Places Text Search API.
    var searchTerm: String {
        switch self {
        // Food
        case .italian:          return "Italian restaurant"
        case .mexican:          return "Mexican restaurant"
        case .japanese:         return "Japanese restaurant sushi"
        case .chinese:          return "Chinese restaurant"
        case .thai:             return "Thai restaurant"
        case .korean:           return "Korean restaurant"
        case .mediterranean:    return "Mediterranean restaurant"
        case .indian:           return "Indian restaurant"
        case .french:           return "French restaurant"
        case .american:         return "American restaurant"
        case .pizza:            return "pizza restaurant"
        case .seafood:          return "seafood restaurant"
        case .steakhouse:       return "steakhouse"
        case .vegan:            return "vegan restaurant"
        case .middleEastern:    return "Middle Eastern restaurant"
        case .southern:         return "Southern comfort food restaurant"
        // Activities
        case .zoo:              return "zoo"
        case .aquarium:         return "aquarium"
        case .bowling:          return "bowling alley"
        case .arcade:           return "arcade game room"
        case .karaoke:          return "karaoke bar"
        case .escapeRoom:       return "escape room"
        case .miniGolf:         return "mini golf"
        case .broadway:         return "theater Broadway show"
        case .cinema:           return "movie theater cinema"
        case .spa:              return "spa wellness"
        case .pottery:          return "pottery studio class"
        case .painting:         return "painting art studio"
        case .rockClimbing:     return "rock climbing gym"
        case .iceSkatng:        return "ice skating rink"
        // Cafe & Dessert
        case .coffee:           return "coffee shop cafe"
        case .matcha:           return "matcha tea cafe"
        case .tea:              return "tea house"
        case .bakery:           return "bakery pastry"
        case .iceCream:         return "ice cream shop"
        case .donuts:           return "donut shop"
        case .cookies:          return "cookie bakery dessert shop"
        case .gelato:           return "gelato shop"
        case .boba:             return "boba tea bubble tea"
        // Nightlife
        case .jazzBar:          return "jazz bar live jazz"
        case .liveMusic:        return "live music venue bar"
        case .comedyClub:       return "comedy club"
        case .rooftopBar:       return "rooftop bar"
        case .speakeasy:        return "speakeasy cocktail bar"
        // Museum
        case .artMuseum:        return "art museum gallery"
        case .historyMuseum:    return "history museum"
        case .scienceMuseum:    return "science museum"
        case .naturalHistory:   return "natural history museum"
        case .photographyMuseum: return "photography museum"
        case .childrensMuseum:  return "children museum"
        // Park
        case .cityPark:         return "city park"
        case .botanicalGarden:  return "botanical garden"
        case .hikingTrail:      return "hiking trail nature park"
        case .beach:            return "beach waterfront"
        case .waterfront:       return "waterfront promenade"
        case .rooftop:          return "rooftop garden terrace"
        // Shopping
        case .vintage:          return "vintage clothing store"
        case .thrift:           return "thrift store secondhand shop"
        case .boutique:         return "boutique fashion store"
        case .markets:          return "market farmers market"
        case .bookstore:        return "bookstore"
        case .recordShop:       return "record store vinyl shop"
        case .artGallery:       return "art gallery"
        case .antique:          return "antique shop"
        // Sightseeing
        case .landmark:         return "landmark tourist attraction"
        case .scenicView:       return "scenic viewpoint overlook"
        case .architecture:     return "architectural landmark historic building"
        case .neighborhoodWalk: return "neighborhood walking tour"
        case .streetArt:        return "street art mural"
        case .historicalSite:   return "historical site monument"
        case .rooftopView:      return "rooftop observation deck view"
        case .concert:          return "concert hall music venue"
        case .openMic:          return "open mic night bar"
        }
    }
}
