//
//  RoutingService.swift
//  Dime
//

import Foundation
import MapKit

enum RoutingService {
    /// Returns an Apple Maps URL for a multi-stop route.
    static func appleMapsURL(for stops: [DateStop]) -> URL? {
        guard let last = stops.last else { return nil }
        var components = URLComponents(string: "maps://")
        components?.queryItems = [
            URLQueryItem(name: "daddr", value: last.address)
        ]
        return components?.url
    }

    /// Returns a Google Maps URL for a multi-stop route.
    static func googleMapsURL(for stops: [DateStop]) -> URL? {
        guard stops.count >= 2 else {
            return appleMapsURL(for: stops)
        }
        let waypoints = stops.dropLast()
            .compactMap { $0.address.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) }
            .joined(separator: "|")
        let dest = stops.last?.address
            .addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let urlString = "https://www.google.com/maps/dir/?api=1&destination=\(dest)&waypoints=\(waypoints)"
        return URL(string: urlString)
    }
} 
