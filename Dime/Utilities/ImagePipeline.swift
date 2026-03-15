//
//  ImagePipeline.swift
//  Dime
//

import Foundation

enum ImagePipeline {
    private static var isConfigured = false

    static func configureSharedCacheIfNeeded() {
        guard !isConfigured else { return }
        // Aggressive cache tuned for image-heavy result screens.
        URLCache.shared = URLCache(
            memoryCapacity: 120 * 1024 * 1024,
            diskCapacity: 500 * 1024 * 1024,
            diskPath: "dime-image-cache"
        )
        isConfigured = true
    }

    static func request(for url: URL) -> URLRequest {
        var request = URLRequest(url: url)
        request.cachePolicy = .returnCacheDataElseLoad
        request.timeoutInterval = 20
        return request
    }

    static func prefetch(urls: [URL], limit: Int = 30) {
        configureSharedCacheIfNeeded()
        let uniqueURLs = Array(Set(urls)).prefix(limit)
        for url in uniqueURLs {
            let request = request(for: url)
            URLSession.shared.dataTask(with: request).resume()
        }
    }
}
