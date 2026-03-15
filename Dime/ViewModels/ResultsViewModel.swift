//
//  ResultsViewModel.swift
//  Dime
//

import Foundation
import EventKit
import Observation
import UIKit

@Observable
@MainActor
final class ResultsViewModel {

    var plan: DatePlan
    var isSaved: Bool       = false
    var routeURL: URL?
    var showRouteAlert: Bool = false
    var headerFeedbackMessage: String?
    var headerFeedbackIsError: Bool = false

    private let savedViewModel: SavedViewModel

    init(plan: DatePlan, savedViewModel: SavedViewModel) {
        self.plan          = plan
        self.savedViewModel = savedViewModel
        self.isSaved = savedViewModel.isSaved(plan)
    }

    // MARK: – Stop management

    func removeStop(_ stop: DateStop) {
        plan.stops.removeAll { $0.id == stop.id }
    }

    func replaceStop(_ stop: DateStop, with alternative: DateStop) {
        guard let idx = plan.stops.firstIndex(where: { $0.id == stop.id }) else { return }
        var updated = alternative
        updated.alternatives = stop.alternatives.filter { $0.id != alternative.id }
        plan.stops[idx] = updated
    }

    func moveStopUp(_ stop: DateStop) {
        guard let idx = plan.stops.firstIndex(where: { $0.id == stop.id }), idx > 0 else { return }
        plan.stops.swapAt(idx, idx - 1)
    }

    func moveStopDown(_ stop: DateStop) {
        guard let idx = plan.stops.firstIndex(where: { $0.id == stop.id }),
              idx < plan.stops.count - 1 else { return }
        plan.stops.swapAt(idx, idx + 1)
    }

    // MARK: – Plan actions

    func savePlan() {
        savedViewModel.save(plan)
        isSaved = true
        setHeaderFeedback("Saved to favorites.", isError: false)
    }

    func shareTextForMessagesOrNotes() -> String {
        var text = "Date Plan - \(plan.location)\n"
        text += "\(plan.date.formatted(.dateTime.weekday(.wide).month(.abbreviated).day().hour().minute()))\n\n"

        for (i, stop) in plan.stops.enumerated() {
            let link = linkURL(for: stop)?.absoluteString ?? ""
            text += "\(i + 1). \(stop.venueName)\n"
            text += "Address: \(stop.address)\n"
            if !link.isEmpty {
                text += "Link: \(link)\n"
            }
            text += "\n"
        }

        text += "Estimated total: \(plan.totalCostText)\n"
        text += "Planned with dime"
        return text
    }

    func messagesShareURL() -> URL? {
        let text = shareTextForMessagesOrNotes()
        guard let encoded = text.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
            return nil
        }
        return URL(string: "sms:&body=\(encoded)")
    }

    func copyPlanForNotes() {
        UIPasteboard.general.string = shareTextForMessagesOrNotes()
        setHeaderFeedback("Copied plan for Notes.", isError: false)
    }

    func reportMessagesUnavailable() {
        setHeaderFeedback("Messages is unavailable on this device.", isError: true)
    }

    func openRoute() {
        if let url = RoutingService.appleMapsURL(for: plan.stops) {
            routeURL       = url
            showRouteAlert = true
        } else {
            setHeaderFeedback("Unable to build a route for these stops.", isError: true)
        }
    }

    func addToCalendar() async {
        let store = EKEventStore()

        let granted: Bool
        do {
            if #available(iOS 17.0, *) {
                granted = try await store.requestFullAccessToEvents()
            } else {
                granted = try await withCheckedThrowingContinuation { continuation in
                    store.requestAccess(to: .event) { ok, error in
                        if let error {
                            continuation.resume(throwing: error)
                        } else {
                            continuation.resume(returning: ok)
                        }
                    }
                }
            }
        } catch {
            setHeaderFeedback("Calendar access failed. Please try again.", isError: true)
            return
        }

        guard granted else {
            setHeaderFeedback("Calendar permission denied.", isError: true)
            return
        }

        guard let calendar = store.defaultCalendarForNewEvents else {
            setHeaderFeedback("No writable calendar found.", isError: true)
            return
        }

        let event = EKEvent(eventStore: store)
        event.calendar = calendar
        event.title = "dime date plan"
        event.location = plan.location
        event.startDate = plan.date
        event.endDate = Calendar.current.date(byAdding: .hour, value: 2, to: plan.date) ?? plan.date.addingTimeInterval(7200)
        event.notes = calendarNotesText()

        do {
            try store.save(event, span: .thisEvent)
            setHeaderFeedback("Added to calendar.", isError: false)
        } catch {
            setHeaderFeedback("Couldn't save event to calendar.", isError: true)
        }
    }

    private func linkURL(for stop: DateStop) -> URL? {
        if let site = stop.websiteURL {
            return site
        }
        let query = "\(stop.venueName) \(stop.address)"
        guard let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
            return nil
        }
        return URL(string: "https://www.google.com/maps/search/?api=1&query=\(encoded)")
    }

    private func setHeaderFeedback(_ message: String, isError: Bool) {
        headerFeedbackMessage = message
        headerFeedbackIsError = isError
    }

    private func calendarNotesText() -> String {
        var text = "Date plan in \(plan.location)\n\n"
        for (index, stop) in plan.stops.enumerated() {
            text += "\(index + 1). \(stop.venueName)\n"
            text += "Address: \(stop.address)\n"
            if let link = linkURL(for: stop)?.absoluteString {
                text += "Link: \(link)\n"
            }
            text += "\n"
        }
        text += "Estimated total: \(plan.totalCostText)"
        return text
    }
}
