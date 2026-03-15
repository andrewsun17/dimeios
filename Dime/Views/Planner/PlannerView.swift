//
//  PlannerView.swift
//  Dime
//

import SwiftUI

// MARK: – Root view

struct PlannerView: View {
    @Bindable var viewModel: PlannerViewModel
    @State private var navigateToResults = false   // local nav state — more reliable than @Observable binding
    @FocusState private var locationFocused: Bool
    let savedViewModel: SavedViewModel

    init(savedViewModel: SavedViewModel, viewModel: PlannerViewModel) {
        self.savedViewModel = savedViewModel
        self.viewModel = viewModel
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Color(.systemBackground).ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 0) {
                        PlannerHeaderView()
                        heroLocationSection
                        formContent
                            .padding(.bottom, 120) // clearance for pinned button
                    }
                }
                .scrollDismissesKeyboard(.interactively)

                // Pinned CTA
                findMyDateButton
                    .padding(.horizontal, 20)
                    .padding(.bottom, 28)
                    .background(
                        LinearGradient(
                            colors: [Color(.systemBackground).opacity(0), Color(.systemBackground)],
                            startPoint: .top, endPoint: .bottom
                        )
                        .frame(height: 100)
                        .allowsHitTesting(false),
                        alignment: .top
                    )
            }
            .navigationBarHidden(true)
            // onChange drives local state — avoids @Observable + Binding<ViewModel> lookup issues
            .onChange(of: viewModel.showResults) { _, newValue in
                if newValue { navigateToResults = true }
            }
            .onAppear {
                viewModel.enforceVibeLimitForStops()
                if viewModel.showResults, viewModel.generatedPlan != nil {
                    navigateToResults = true
                }
            }
            .navigationDestination(isPresented: $navigateToResults) {
                if let plan = viewModel.generatedPlan {
                    ResultsView(plan: plan, savedViewModel: savedViewModel)
                }
            }
        }
    }

    // MARK: – Hero location (full-width, above the rest of the form)

    private var heroLocationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Where's the date?")
                .font(.dime(size: 22, weight: .black))
                .foregroundStyle(Color.dimeText)

            // Large search bar
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.dimeRed)
                        .frame(width: 36, height: 36)
                    Image(systemName: "location.fill")
                        .font(.dime(size: 15, weight: .bold))
                        .foregroundStyle(.white)
                }

                TextField("City or neighborhood", text: $viewModel.location)
                    .font(.dime(.body, weight: .medium))
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.words)
                    .submitLabel(.done)
                    .focused($locationFocused)
                    .task(id: viewModel.location) {
                        await viewModel.triggerLocationAutocomplete(viewModel.location)
                    }

                if !viewModel.location.isEmpty {
                    // Green checkmark when a valid Google place is locked in
                    if viewModel.isLocationValidated {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.dime(size: 18))
                            .foregroundStyle(.green)
                    }
                    Button {
                        viewModel.location = ""
                        viewModel.isLocationValidated = false
                        viewModel.dismissLocationSuggestions()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.dime(size: 18))
                            .foregroundStyle(Color(.systemGray3))
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(
                        locationFocused ? Color.dimeRed : Color(.systemGray4),
                        lineWidth: locationFocused ? 2 : 1
                    )
            )
            .shadow(color: Color.dimeRed.opacity(locationFocused ? 0.12 : 0), radius: 8, y: 4)

            // Autocomplete suggestions dropdown
            if viewModel.showLocationSuggestions {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(viewModel.locationSuggestions) { suggestion in
                        Button {
                            viewModel.selectLocationSuggestion(suggestion)
                            locationFocused = false
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "mappin.circle.fill")
                                    .font(.dime(size: 20))
                                    .foregroundStyle(Color.dimeRed)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(suggestion.mainText)
                                        .font(.dime(.subheadline, weight: .semibold))
                                        .foregroundStyle(Color.dimeText)
                                    if !suggestion.secondaryText.isEmpty {
                                        Text(suggestion.secondaryText)
                                            .font(.dime(.caption))
                                            .foregroundStyle(Color(.secondaryLabel))
                                    }
                                }
                                Spacer()
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                        }
                        if suggestion.id != viewModel.locationSuggestions.last?.id {
                            Divider()
                                .padding(.leading, 46)
                        }
                    }
                }
                .background(Color(.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 24)
        .background(Color(.secondarySystemBackground))
        .onChange(of: locationFocused) { _, focused in
            if !focused { viewModel.dismissLocationSuggestions() }
        }
    }

    // MARK: – Stacked form content

    private var formContent: some View {
        VStack(alignment: .leading, spacing: 28) {
            whenSection
            budgetSection
            stopsSection
            vibeSection
            if !viewModel.availableSubcategories.isEmpty {
                refineSection
            }
            if let err = viewModel.errorMessage {
                ErrorBanner(message: err)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 28)
    }

    // MARK: – Date & time

    private var whenSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "WHEN")
            HStack {
                Image(systemName: "calendar")
                    .font(.dime(size: 16, weight: .medium))
                    .foregroundStyle(Color.dimeRed)
                DatePicker(
                    "",
                    selection: $viewModel.date,
                    in: Date()...,
                    displayedComponents: [.date, .hourAndMinute]
                )
                .datePickerStyle(.compact)
                .tint(Color.dimeRed)
                .labelsHidden()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }

    // MARK: – Budget

    private var budgetSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                SectionLabel(text: "BUDGET")
                Spacer()
                Text(viewModel.budgetLabel)
                    .font(.dime(.subheadline, weight: .bold))
                    .foregroundStyle(Color.dimeRed)
            }
            DualHandleSlider(
                lowerValue: $viewModel.budgetMin,
                upperValue: $viewModel.budgetMax,
                range: Constants.Budget.minimum...Constants.Budget.maximum,
                step: Constants.Budget.step
            )
            HStack {
                Text("$0")
                    .font(.dime(.caption, weight: .medium))
                    .foregroundStyle(Color.dimeSub)
                Spacer()
                Text("$200+")
                    .font(.dime(.caption, weight: .medium))
                    .foregroundStyle(Color.dimeSub)
            }
        }
    }

    // MARK: – Stops

    private var stopsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                SectionLabel(text: "STOPS")
                Spacer()
                Text("\(viewModel.numberOfStops) stop\(viewModel.numberOfStops == 1 ? "" : "s")")
                    .font(.dime(.subheadline, weight: .bold))
                    .foregroundStyle(Color.dimeRed)
            }

            HStack(spacing: 12) {
                StepperButton(icon: "minus") {
                    if viewModel.numberOfStops > Constants.Stops.minimum {
                        viewModel.numberOfStops -= 1
                    }
                }
                .disabled(viewModel.numberOfStops <= Constants.Stops.minimum)

                // Dot track
                HStack(spacing: 10) {
                    ForEach(1...Constants.Stops.maximum, id: \.self) { i in
                        Capsule()
                            .fill(i <= viewModel.numberOfStops ? Color.dimeRed : Color(.systemGray4))
                            .frame(width: i <= viewModel.numberOfStops ? 28 : 10, height: 10)
                    }
                }
                .frame(maxWidth: .infinity)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: viewModel.numberOfStops)

                StepperButton(icon: "plus") {
                    if viewModel.numberOfStops < Constants.Stops.maximum {
                        viewModel.numberOfStops += 1
                    }
                }
                .disabled(viewModel.numberOfStops >= Constants.Stops.maximum)
            }
        }
    }

    // MARK: – Vibe check grid

    private var vibeSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionLabel(text: "WHAT'S THE VIBE?")
            LazyVGrid(
                columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())],
                spacing: 10
            ) {
                ForEach(VibeCategory.allCases, id: \.self) { vibe in
                    let isSelected = viewModel.selectedVibes.contains(vibe)
                    let limitReached = viewModel.selectedVibes.count >= viewModel.numberOfStops
                    VibeCard(
                        vibe: vibe,
                        isSelected: isSelected,
                        selectionOrder: viewModel.selectionOrder(for: vibe),
                        isDisabled: !isSelected && limitReached
                    ) {
                        viewModel.toggleVibe(vibe)
                    }
                }
            }
        }
    }

    // MARK: – Refine tag cloud (grouped per selected vibe)

    private var refineSection: some View {
        VStack(alignment: .leading, spacing: 22) {
            SectionLabel(text: "REFINE YOUR VIBE")

            // Render one group per selected vibe, in user-selected order.
            ForEach(viewModel.selectedVibeOrder, id: \.self) { vibe in
                VStack(alignment: .leading, spacing: 10) {
                    // Per-category label
                    HStack(spacing: 6) {
                        Image(systemName: vibe.icon)
                            .font(.dime(size: 11, weight: .bold))
                            .foregroundStyle(Color.dimeRed)
                        Text(vibe.rawValue.uppercased())
                            .font(.dime(size: 11, weight: .bold))
                            .foregroundStyle(Color.dimeRed)
                            .kerning(0.8)
                    }

                    FlowTagLayout(spacing: 8) {
                        ForEach(vibe.subcategories, id: \.self) { sub in
                            SubcategoryPill(
                                subcategory: sub,
                                isSelected: viewModel.selectedSubcategories.contains(sub)
                            ) {
                                viewModel.toggleSubcategory(sub)
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: – Find My Date CTA

    private var findMyDateButton: some View {
        Button {
            Task { await viewModel.generatePlan() }
        } label: {
            HStack(spacing: 10) {
                if viewModel.isLoading {
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(0.9)
                } else {
                    Image(systemName: "sparkles")
                        .font(.dime(size: 16, weight: .bold))
                }
                Text(viewModel.isLoading ? "Finding spots…" : "Find My Date")
                    .font(.dime(.headline, weight: .bold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(Color.dimeRed.opacity(viewModel.isLoading ? 0.6 : 1.0))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: Color.dimeRed.opacity(0.35), radius: 12, y: 6)
        }
        // Only disable during active loading — invalid-form errors are shown inline via errorMessage
        .disabled(viewModel.isLoading)
    }
}

// MARK: – Header

struct PlannerHeaderView: View {
    var body: some View {
        HStack {
            Spacer()
            Text("dime")
                .font(.dime(size: 28, weight: .black))
                .foregroundStyle(Color.dimeRed)
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 6)
        .background(Color(.systemBackground))
        .overlay(
            Divider()
                .opacity(0.6),
            alignment: .bottom
        )
    }
}

// MARK: – Reusable sub-components

private struct SectionLabel: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.dime(size: 11, weight: .bold))
            .kerning(1.2)
            .foregroundStyle(Color.dimeSub)
    }
}

private struct ErrorBanner: View {
    let message: String
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.circle.fill")
                .foregroundStyle(Color.dimeRed)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(Color.dimeText)
            Spacer()
        }
        .padding(14)
        .background(Color.dimeRedLight)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

private struct StepperButton: View {
    let icon: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.dime(size: 15, weight: .bold))
                .foregroundStyle(Color.dimeRed)
                .frame(width: 40, height: 40)
                .background(Color.dimeRedLight)
                .clipShape(Circle())
        }
    }
}

// MARK: – Vibe card (primary category)

private struct VibeCard: View {
    let vibe: VibeCategory
    let isSelected: Bool
    let selectionOrder: Int?
    let isDisabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(isSelected ? .white.opacity(0.25) : Color.dimeRedLight)
                        .frame(width: 44, height: 44)
                    Image(systemName: vibe.icon)
                        .font(.dime(size: 20, weight: .medium))
                        .foregroundStyle(isSelected ? .white : Color.dimeRed)

                    if let selectionOrder {
                        Text("\(selectionOrder)")
                            .font(.dime(size: 10, weight: .black))
                            .foregroundStyle(isSelected ? Color.dimeRed : .white)
                            .frame(width: 16, height: 16)
                            .background(isSelected ? .white : Color.dimeRed)
                            .clipShape(Circle())
                            .overlay(
                                Circle().stroke(isSelected ? Color.dimeRed.opacity(0.25) : .white.opacity(0.85), lineWidth: 1)
                            )
                            .offset(x: 16, y: -16)
                    }
                }
                Text(vibe.rawValue)
                    .font(.dime(size: 11, weight: .semibold))
                    .foregroundStyle(isSelected ? .white : Color.dimeText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(isSelected ? Color.dimeRed : Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(
                        isSelected ? Color.clear : Color(.systemGray4),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
        .opacity(isDisabled ? 0.55 : 1.0)
        .disabled(isDisabled)
    }
}

// MARK: – Subcategory pill (tag cloud)

private struct SubcategoryPill: View {
    let subcategory: Subcategory
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(subcategory.rawValue)
                .font(.dime(size: 13, weight: .semibold))
                .foregroundStyle(isSelected ? Color.dimeRed : Color.dimeText)
                .padding(.horizontal, 13)
                .padding(.vertical, 8)
                .background(isSelected ? Color.dimeRedLight : Color(.secondarySystemBackground))
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .strokeBorder(
                            isSelected ? Color.dimeRed : Color(.systemGray4),
                            lineWidth: isSelected ? 1.5 : 1
                        )
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: – Flow layout for tag cloud

private struct FlowTagLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = computeRows(subviews: subviews, maxWidth: proposal.width ?? 0)
        let rowHeights: [CGFloat] = rows.map { row in
            row.map { $0.sizeThatFits(.unspecified).height }.max() ?? 0
        }
        let totalSpacing = spacing * CGFloat(max(rowHeights.count - 1, 0))
        let totalHeight  = rowHeights.reduce(0, +) + totalSpacing
        return CGSize(width: proposal.width ?? 0, height: max(totalHeight, 0))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = computeRows(subviews: subviews, maxWidth: bounds.width)
        var y = bounds.minY
        for row in rows {
            var x = bounds.minX
            let rowH = row.map { $0.sizeThatFits(.unspecified).height }.max() ?? 0
            for view in row {
                let size = view.sizeThatFits(.unspecified)
                view.place(at: CGPoint(x: x, y: y), proposal: .unspecified)
                x += size.width + spacing
            }
            y += rowH + spacing
        }
    }

    private func computeRows(subviews: Subviews, maxWidth: CGFloat) -> [[LayoutSubview]] {
        var rows: [[LayoutSubview]] = [[]]
        var rowWidth: CGFloat = 0
        for view in subviews {
            let w = view.sizeThatFits(.unspecified).width
            if rowWidth + w > maxWidth, !rows[rows.count - 1].isEmpty {
                rows.append([])
                rowWidth = 0
            }
            rows[rows.count - 1].append(view)
            rowWidth += w + spacing
        }
        return rows
    }
}

// MARK: – Preview

#Preview {
    PlannerView(savedViewModel: SavedViewModel(), viewModel: PlannerViewModel())
}
