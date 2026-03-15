//
//  ResultsView.swift
//  Dime
//

import SwiftUI

struct ResultsView: View {
    @State private var viewModel: ResultsViewModel
    @Environment(\.openURL) private var openURL
    @State private var showShareOptions = false
    @State private var showCopyConfirmation = false

    init(plan: DatePlan, savedViewModel: SavedViewModel) {
        _viewModel = State(initialValue: ResultsViewModel(plan: plan, savedViewModel: savedViewModel))
    }

    var body: some View {
        ZStack {
            if viewModel.plan.stops.isEmpty {
                EmptyStateView(
                    sfSymbol: "mappin.slash",
                    title: "No stops left",
                    message: "You removed all stops. Go back to plan a new date.",
                    actionTitle: nil
                )
            } else {
                ScrollView {
                    LazyVStack(spacing: 16) {
                        // Header
                        ResultsHeaderView(
                            plan: viewModel.plan,
                            onRoute:    { viewModel.openRoute() },
                            onSave:     { viewModel.savePlan() },
                            onCalendar: {
                                Task { await viewModel.addToCalendar() }
                            },
                            onShare:    { showShareOptions = true },
                            isSaved:    viewModel.isSaved,
                            feedbackMessage: viewModel.headerFeedbackMessage,
                            feedbackIsError: viewModel.headerFeedbackIsError
                        )
                        .padding(.horizontal)
                        .padding(.top, 8)

                        // Stop cards
                        ForEach(Array(viewModel.plan.stops.enumerated()), id: \.element.id) { idx, stop in
                            DateStopCardView(
                                stop: stop,
                                stopNumber: idx + 1,
                                canMoveUp: idx > 0,
                                canMoveDown: idx < viewModel.plan.stops.count - 1,
                                onMoveUp: {
                                    viewModel.moveStopUp(stop)
                                },
                                onMoveDown: {
                                    viewModel.moveStopDown(stop)
                                },
                                onRemove: {
                                    viewModel.removeStop(stop)
                                },
                                onSwapAlternative: { alt in
                                    viewModel.replaceStop(stop, with: alt)
                                }
                            )
                            .padding(.horizontal)
                            .transition(.asymmetric(
                                insertion: .scale(scale: 0.95).combined(with: .opacity),
                                removal:   .scale(scale: 0.9).combined(with: .opacity)
                            ))
                        }

                        Spacer().frame(height: 32)
                    }
                }
            }
        }
        .navigationTitle("Your Date Plan")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    viewModel.savePlan()
                } label: {
                    Image(systemName: viewModel.isSaved ? "heart.fill" : "heart")
                        .foregroundStyle(Color.dimeRed)
                }
            }
        }
        .confirmationDialog(
            "Open in Maps",
            isPresented: $viewModel.showRouteAlert,
            titleVisibility: .visible
        ) {
            if let url = viewModel.routeURL {
                Button("Open in Apple Maps") { openURL(url) }
            }
            if let url = RoutingService.googleMapsURL(for: viewModel.plan.stops) {
                Button("Open in Google Maps") { openURL(url) }
            }
            Button("Cancel", role: .cancel) {}
        }
        .confirmationDialog(
            "Share Plan",
            isPresented: $showShareOptions,
            titleVisibility: .visible
        ) {
            Button("Share via Messages") {
                if let url = viewModel.messagesShareURL() {
                    openURL(url)
                } else {
                    viewModel.reportMessagesUnavailable()
                }
            }
            Button("Copy for Notes") {
                viewModel.copyPlanForNotes()
                showCopyConfirmation = true
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Choose how you want to share your date plan.")
        }
        .alert("Copied for Notes", isPresented: $showCopyConfirmation) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your date plan with venue links is on the clipboard.")
        }
        .onAppear {
            let allPhotoURLs = viewModel.plan.stops.flatMap { stop in
                stop.photoURLs + stop.alternatives.flatMap(\.photoURLs)
            }
            ImagePipeline.prefetch(urls: allPhotoURLs, limit: 40)
        }
    }
}

#Preview {
    NavigationStack {
        ResultsView(plan: MockData.plan, savedViewModel: SavedViewModel())
    }
}
