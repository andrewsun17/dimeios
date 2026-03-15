//
//  MainTabView.swift
//  Dime
//

import SwiftUI

struct MainTabView: View {
    @State private var savedViewModel   = SavedViewModel()
    @State private var plannerViewModel = PlannerViewModel()
    @State private var preferences      = UserPreferences()
    @State private var selectedTab      = 0

    var body: some View {
        TabView(selection: $selectedTab) {

            PlannerView(savedViewModel: savedViewModel, viewModel: plannerViewModel)
                .tabItem {
                    Label("Planner", systemImage: "wand.and.stars")
                }
                .tag(0)

            SavedView(viewModel: savedViewModel)
                .tabItem {
                    Label("Saved", systemImage: "heart.fill")
                }
                .tag(1)

            SettingsView(viewModel: SettingsViewModel(preferences: preferences))
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(2)
        }
        .tint(Color.dimeRed)
    }
}

#Preview {
    MainTabView()
}
