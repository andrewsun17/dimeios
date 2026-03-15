//
//  SettingsView.swift
//  Dime
//

import SwiftUI

struct SettingsView: View {
    @Bindable var viewModel: SettingsViewModel

    var body: some View {
        NavigationStack {
            Form {

                // MARK: – Preferences
                Section {
                    HStack {
                        Label("Home City", systemImage: "house.fill")
                            .foregroundStyle(Color.dimeText)
                        Spacer()
                        TextField("e.g. New York, NY", text: $viewModel.preferences.homeCity)
                            .multilineTextAlignment(.trailing)
                            .foregroundStyle(Color.dimeSub)
                    }
                } header: {
                    Text("Preferences")
                }

                Section {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Default Budget", systemImage: "dollarsign.circle.fill")
                            .foregroundStyle(Color.dimeText)

                        DualHandleSlider(
                            lowerValue: $viewModel.preferences.defaultBudgetMin,
                            upperValue: $viewModel.preferences.defaultBudgetMax,
                            range: Constants.Budget.minimum...Constants.Budget.maximum,
                            step: Constants.Budget.step
                        )

                        HStack {
                            Text("$\(Int(viewModel.preferences.defaultBudgetMin))")
                                .font(.dime(.caption, weight: .semibold))
                                .foregroundStyle(Color.dimeRed)
                            Spacer()
                            Text(viewModel.preferences.defaultBudgetMax >= Constants.Budget.maximum
                                 ? "$200+" : "$\(Int(viewModel.preferences.defaultBudgetMax))")
                                .font(.dime(.caption, weight: .semibold))
                                .foregroundStyle(Color.dimeRed)
                        }
                    }
                    .padding(.vertical, 6)
                }

                // MARK: – Notifications (placeholder)
                Section {
                    Toggle(isOn: $viewModel.preferences.notificationsEnabled) {
                        Label("Date reminders", systemImage: "bell.fill")
                    }
                    .tint(Color.dimeRed)
                } header: {
                    Text("Notifications")
                } footer: {
                    Text("Get a reminder 1 hour before your planned date.")
                }

                // MARK: – About
                Section {
                    HStack {
                        Label("Version", systemImage: "info.circle.fill")
                        Spacer()
                        Text("\(viewModel.appVersion) (\(viewModel.buildNumber))")
                            .foregroundStyle(Color.dimeSub)
                    }

                    Link(destination: URL(string: "https://dimeapp.co/privacy")!) {
                        Label("Privacy Policy", systemImage: "lock.shield.fill")
                            .foregroundStyle(Color.dimeText)
                    }

                    Link(destination: URL(string: "mailto:support@dimeapp.co")!) {
                        Label("Contact Support", systemImage: "envelope.fill")
                            .foregroundStyle(Color.dimeText)
                    }
                } header: {
                    Text("About")
                }

                // MARK: – Logo footer
                Section {
                    VStack(spacing: 6) {
                        HStack(spacing: 4) {
                            Image(systemName: "film")
                                .font(.dime(size: 14, weight: .bold))
                                .foregroundStyle(Color.dimeRed)
                            Text("dime")
                                .font(.dime(.headline, weight: .black))
                                .foregroundStyle(Color.dimeRed)
                        }
                        Text("affordable dates, zero compromise")
                            .font(.caption)
                            .foregroundStyle(Color.dimeSub)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
                .listRowBackground(Color.clear)
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .tint(Color.dimeRed)
        }
    }
}

#Preview {
    SettingsView(viewModel: SettingsViewModel())
}
