//
//  DimeApp.swift
//  Dime
//
//  Created by Andrew Sun on 3/12/26.
//

import SwiftUI

@main
struct DimeApp: App {
    init() {
        ImagePipeline.configureSharedCacheIfNeeded()
    }

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environment(\.font, .dime(.body))
        }
    }
}
