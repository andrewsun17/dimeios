//
//  SavedView.swift
//  Dime
//

import SwiftUI

struct SavedView: View {
    @Bindable var viewModel: SavedViewModel
    @State private var selectedPlan: DatePlan?

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.savedPlans.isEmpty {
                    EmptyStateView(
                        sfSymbol: "heart.slash",
                        title: "No saved plans yet",
                        message: "Tap the heart on any date plan to save it here for later."
                    )
                } else {
                    List {
                        ForEach(viewModel.savedPlans) { plan in
                            SavedPlanRowView(
                                plan: plan,
                                onDelete: { viewModel.delete(plan) }
                            )
                            .padding(.vertical, 4)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                selectedPlan = plan
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    viewModel.delete(plan)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                            .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Saved")
            .navigationBarTitleDisplayMode(.large)
            .navigationDestination(item: $selectedPlan) { plan in
                ResultsView(plan: plan, savedViewModel: viewModel)
            }
        }
    }
}

#Preview {
    let vm = SavedViewModel()
    MockData.savedPlans.forEach { vm.save($0) }
    return SavedView(viewModel: vm)
}
