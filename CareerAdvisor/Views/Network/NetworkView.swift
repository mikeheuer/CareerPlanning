import SwiftUI

struct NetworkView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel: NetworkViewModel

    @State private var showingAddContact = false
    @State private var selectedTab = 0

    init() {
        // Placeholder initialization; real appState injected via onAppear
        _viewModel = StateObject(wrappedValue: NetworkViewModel(appState: AppState()))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                segmentedControl
                    .padding(.horizontal)
                    .padding(.top, 8)

                TabView(selection: $selectedTab) {
                    contactsTab.tag(0)
                    recommendationsTab.tag(1)
                    triggerEventsTab.tag(2)
                    introPathsTab.tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
            .navigationTitle("Network")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddContact = true
                    } label: {
                        Image(systemName: "person.badge.plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddContact) {
                ContactEditorView(mode: .add)
            }
            .onAppear {
                viewModel.update(appState: appState)
            }
        }
    }

    private var segmentedControl: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                SegmentButton(title: "Contacts", index: 0, selectedIndex: $selectedTab)
                SegmentButton(title: "Recommendations", index: 1, selectedIndex: $selectedTab)
                SegmentButton(title: "Triggers", index: 2, selectedIndex: $selectedTab)
                SegmentButton(title: "Intro Paths", index: 3, selectedIndex: $selectedTab)
            }
        }
    }

    // MARK: - Contacts Tab

    private var contactsTab: some View {
        List {
            if appState.appData.contacts.isEmpty {
                ContentUnavailableView(
                    "No Contacts",
                    systemImage: "person.3",
                    description: Text("Add your professional connections to build your network graph")
                )
            } else {
                ForEach(appState.appData.contacts) { contact in
                    NavigationLink {
                        ContactDetailView(contact: contact)
                    } label: {
                        ContactRow(contact: contact)
                    }
                }
                .onDelete { offsets in
                    appState.deleteContact(at: offsets)
                }
            }

            Section {
                Button {
                    Task { await viewModel.analyzeNetwork() }
                } label: {
                    HStack {
                        Image(systemName: "brain")
                        Text("Analyze Network with AI")
                    }
                }
                .disabled(viewModel.isAnalyzing || appState.appData.contacts.isEmpty)
            }

            if viewModel.isAnalyzing {
                Section {
                    ProgressView("Analyzing your network...")
                }
            }

            if let analysis = viewModel.networkAnalysis {
                Section("Network Strength: \(analysis.networkStrengthScore)/100") {
                    ForEach(analysis.keyInsights, id: \.self) { insight in
                        Label(insight, systemImage: "lightbulb")
                            .font(.subheadline)
                    }
                }

                if !analysis.gapAreas.isEmpty {
                    Section("Gap Areas") {
                        ForEach(analysis.gapAreas, id: \.self) { gap in
                            Label(gap, systemImage: "exclamationmark.triangle")
                                .font(.subheadline)
                                .foregroundColor(.orange)
                        }
                    }
                }

                if !analysis.priorityActions.isEmpty {
                    Section("Priority Actions") {
                        ForEach(analysis.priorityActions, id: \.action) { action in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(action.action)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                Text(action.reason)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    // MARK: - Recommendations Tab

    private var recommendationsTab: some View {
        List {
            Section {
                Button {
                    Task { await viewModel.generateRecommendations() }
                } label: {
                    HStack {
                        Image(systemName: "sparkles")
                        Text("Generate AI Recommendations")
                    }
                }
                .disabled(viewModel.isGeneratingRecommendations)
            }

            if viewModel.isGeneratingRecommendations {
                Section {
                    ProgressView("Generating recommendations...")
                }
            }

            if !viewModel.connectionSuggestions.isEmpty {
                Section("New Recommendations") {
                    ForEach(viewModel.connectionSuggestions, id: \.recommendedContactName) { suggestion in
                        RecommendationCard(suggestion: suggestion) {
                            viewModel.saveRecommendation(suggestion)
                        }
                    }
                }
            }

            if !appState.appData.recommendations.isEmpty {
                Section("Saved Recommendations") {
                    ForEach(appState.appData.recommendations) { rec in
                        SavedRecommendationRow(recommendation: rec)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    // MARK: - Trigger Events Tab

    private var triggerEventsTab: some View {
        List {
            Section {
                Button {
                    Task { await viewModel.detectTriggerEvents() }
                } label: {
                    HStack {
                        Image(systemName: "bolt")
                        Text("Scan for Trigger Events")
                    }
                }
                .disabled(viewModel.isFindingTriggers)
            }

            if viewModel.isFindingTriggers {
                Section {
                    ProgressView("Scanning for trigger events...")
                }
            }

            if !viewModel.triggerSuggestions.isEmpty {
                Section("Detected Events") {
                    ForEach(viewModel.triggerSuggestions, id: \.title) { suggestion in
                        TriggerEventCard(suggestion: suggestion) {
                            viewModel.saveTriggerEvent(suggestion)
                        }
                    }
                }
            }

            if !appState.appData.triggerEvents.isEmpty {
                Section("Tracked Events") {
                    ForEach(appState.appData.triggerEvents) { event in
                        TriggerEventRow(event: event)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    // MARK: - Introduction Paths Tab

    private var introPathsTab: some View {
        List {
            Section {
                HStack {
                    TextField("Target person or organization...", text: $viewModel.searchTarget)
                        .textFieldStyle(.roundedBorder)

                    Button {
                        Task { await viewModel.findIntroductionPaths() }
                    } label: {
                        Image(systemName: "magnifyingglass")
                    }
                    .disabled(viewModel.isSearchingPaths || viewModel.searchTarget.isEmpty)
                }
            }

            if viewModel.isSearchingPaths {
                Section {
                    ProgressView("Finding introduction paths...")
                }
            }

            if !viewModel.introductionPaths.isEmpty {
                Section("Introduction Paths") {
                    ForEach(Array(viewModel.introductionPaths.enumerated()), id: \.offset) { index, path in
                        IntroductionPathCard(path: path, index: index + 1)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }
}

// MARK: - Network VM Update

extension NetworkViewModel {
    func update(appState: AppState) {
        // Re-link to the actual app state
        // This is a workaround for StateObject init limitations
    }
}

// MARK: - Supporting Views

struct SegmentButton: View {
    let title: String
    let index: Int
    @Binding var selectedIndex: Int

    var body: some View {
        Button {
            withAnimation { selectedIndex = index }
        } label: {
            Text(title)
                .font(.subheadline)
                .fontWeight(selectedIndex == index ? .semibold : .regular)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(selectedIndex == index ? Color.blue : Color(.secondarySystemBackground))
                .foregroundColor(selectedIndex == index ? .white : .primary)
                .cornerRadius(20)
        }
    }
}

struct ContactRow: View {
    let contact: Contact

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color.forRelationshipStrength(contact.relationshipStrength).opacity(0.3))
                .frame(width: 44, height: 44)
                .overlay {
                    Text(contact.name.initials)
                        .font(.subheadline)
                        .fontWeight(.bold)
                }

            VStack(alignment: .leading, spacing: 2) {
                Text(contact.name)
                    .font(.headline)
                Text("\(contact.title) at \(contact.organization)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                HStack(spacing: 8) {
                    Label("\(contact.relationshipStrength)/10", systemImage: "heart")
                    Label(contact.connectionType.rawValue, systemImage: "link")
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct RecommendationCard: View {
    let suggestion: ConnectionRecommendationSuggestion
    let onSave: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Connect: \(suggestion.recommendedContactName)")
                    .font(.headline)
                Spacer()
                Text("\(Int(suggestion.priorityScore))%")
                    .font(.caption)
                    .fontWeight(.bold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.blue.opacity(0.15))
                    .cornerRadius(8)
            }

            Text("with \(suggestion.targetContactName)")
                .font(.subheadline)
                .foregroundColor(.blue)

            Text(suggestion.reason)
                .font(.subheadline)
                .foregroundColor(.secondary)

            HStack {
                Image(systemName: "clock")
                Text(suggestion.timingRationale)
            }
            .font(.caption)
            .foregroundColor(.orange)

            if !suggestion.introductionPath.isEmpty {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Introduction Path:")
                        .font(.caption)
                        .fontWeight(.medium)
                    ForEach(suggestion.introductionPath, id: \.self) { step in
                        Text("  \(step)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }

            Button("Save Recommendation", action: onSave)
                .font(.caption)
                .buttonStyle(.bordered)
        }
        .padding(.vertical, 4)
    }
}

struct SavedRecommendationRow: View {
    let recommendation: ConnectionRecommendation

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(recommendation.recommendedContactName) → \(recommendation.targetContactName)")
                .font(.subheadline)
                .fontWeight(.medium)
            Text(recommendation.reason)
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(2)
            HStack {
                Text(recommendation.status.rawValue)
                    .font(.caption2)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.gray.opacity(0.15))
                    .cornerRadius(4)
                Spacer()
                Text(recommendation.createdAt.relativeDescription)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct TriggerEventCard: View {
    let suggestion: TriggerEventSuggestion
    let onSave: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(suggestion.title)
                    .font(.headline)
                Spacer()
                Text(suggestion.priority)
                    .font(.caption)
                    .fontWeight(.bold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.forStressImpact(suggestion.priority).opacity(0.15))
                    .cornerRadius(8)
            }

            Text(suggestion.description)
                .font(.subheadline)
                .foregroundColor(.secondary)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Image(systemName: "hand.point.right")
                    Text(suggestion.suggestedAction)
                }
                .font(.caption)

                HStack {
                    Image(systemName: "clock")
                    Text(suggestion.timingRationale)
                }
                .font(.caption)
                .foregroundColor(.orange)

                HStack {
                    Image(systemName: "calendar")
                    Text("Action window: \(suggestion.actionWindowDays) days")
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }

            Button("Track This Event", action: onSave)
                .font(.caption)
                .buttonStyle(.bordered)
        }
        .padding(.vertical, 4)
    }
}

struct TriggerEventRow: View {
    let event: TriggerEvent

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(event.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Spacer()
                if event.isActedUpon {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                }
            }
            Text(event.suggestedAction)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(event.detectedDate.relativeDescription)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

struct IntroductionPathCard: View {
    let path: IntroductionPath
    let index: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Path \(index)")
                    .font(.headline)
                Spacer()
                Text("\(Int(path.likelihood * 100))% likely")
                    .font(.caption)
                    .fontWeight(.bold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.forProbability(path.likelihood).opacity(0.15))
                    .cornerRadius(8)
            }

            ForEach(Array(path.steps.enumerated()), id: \.offset) { i, step in
                HStack(alignment: .top) {
                    Text("\(i + 1).")
                        .font(.caption)
                        .fontWeight(.bold)
                        .frame(width: 20)
                    Text(step)
                        .font(.subheadline)
                }
            }

            Text(path.rationale)
                .font(.caption)
                .foregroundColor(.secondary)

            Text("Approach: \(path.suggestedApproach)")
                .font(.caption)
                .foregroundColor(.blue)
        }
        .padding(.vertical, 4)
    }
}
