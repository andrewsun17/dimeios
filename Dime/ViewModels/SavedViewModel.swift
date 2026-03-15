//
//  SavedViewModel.swift
//  Dime
//

import Foundation
import Observation

@Observable
final class SavedViewModel {

    var savedPlans: [DatePlan] = []

    init() { load() }

    func save(_ plan: DatePlan) {
        guard !savedPlans.contains(where: { $0.id == plan.id }) else { return }
        savedPlans.insert(plan, at: 0)
        persist()
    }

    func isSaved(_ plan: DatePlan) -> Bool {
        savedPlans.contains(where: { $0.id == plan.id })
    }

    func delete(_ plan: DatePlan) {
        savedPlans.removeAll { $0.id == plan.id }
        persist()
    }

    func delete(at offsets: IndexSet) {
        // Manual removal to avoid requiring SwiftUI import in this layer
        let indices = offsets.sorted().reversed()
        for idx in indices where savedPlans.indices.contains(idx) {
            savedPlans.remove(at: idx)
        }
        persist()
    }

    // MARK: – Persistence

    private func persist() {
        guard let data = try? JSONEncoder().encode(savedPlans) else { return }
        UserDefaults.standard.set(data, forKey: Constants.Storage.savedPlansKey)
    }

    private func load() {
        guard
            let data  = UserDefaults.standard.data(forKey: Constants.Storage.savedPlansKey),
            let plans = try? JSONDecoder().decode([DatePlan].self, from: data)
        else { return }
        savedPlans = plans
    }
}
