import Foundation
import SwiftUI

// MARK: - Network View Model

class NetworkViewModel: ObservableObject {
    @Published var networkAnalysis: NetworkAnalysis?
    @Published var introductionPaths: [IntroductionPath] = []
    @Published var triggerSuggestions: [TriggerEventSuggestion] = []
    @Published var connectionSuggestions: [ConnectionRecommendationSuggestion] = []
    @Published var isAnalyzing = false
    @Published var isSearchingPaths = false
    @Published var isFindingTriggers = false
    @Published var isGeneratingRecommendations = false
    @Published var errorMessage: String?
    @Published var searchTarget = ""

    private weak var appState: AppState?

    init(appState: AppState) {
        self.appState = appState
    }

    // MARK: - Network Analysis

    func analyzeNetwork() async {
        guard let appState = appState, let engine = appState.relationshipEngine else {
            await MainActor.run { errorMessage = "Configure your API key in Settings first." }
            return
        }

        await MainActor.run { isAnalyzing = true; errorMessage = nil }

        do {
            let analysis = try await engine.analyzeNetwork(
                contacts: appState.appData.contacts,
                goals: appState.appData.goals,
                userProfile: appState.appData.userProfile
            )
            await MainActor.run {
                self.networkAnalysis = analysis
                self.isAnalyzing = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isAnalyzing = false
            }
        }
    }

    // MARK: - Introduction Paths

    func findIntroductionPaths() async {
        guard let appState = appState, let engine = appState.relationshipEngine else {
            await MainActor.run { errorMessage = "Configure your API key in Settings first." }
            return
        }

        guard !searchTarget.isEmpty else {
            await MainActor.run { errorMessage = "Enter a target person or organization." }
            return
        }

        await MainActor.run { isSearchingPaths = true; errorMessage = nil }

        do {
            let paths = try await engine.findIntroductionPaths(
                target: searchTarget,
                contacts: appState.appData.contacts,
                userProfile: appState.appData.userProfile
            )
            await MainActor.run {
                self.introductionPaths = paths
                self.isSearchingPaths = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isSearchingPaths = false
            }
        }
    }

    // MARK: - Trigger Events

    func detectTriggerEvents(context: String = "") async {
        guard let appState = appState, let engine = appState.relationshipEngine else {
            await MainActor.run { errorMessage = "Configure your API key in Settings first." }
            return
        }

        await MainActor.run { isFindingTriggers = true; errorMessage = nil }

        do {
            let suggestions = try await engine.analyzeTriggerEvents(
                contacts: appState.appData.contacts,
                organizations: appState.appData.organizations,
                goals: appState.appData.goals,
                userProfile: appState.appData.userProfile,
                recentContext: context
            )
            await MainActor.run {
                self.triggerSuggestions = suggestions
                self.isFindingTriggers = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isFindingTriggers = false
            }
        }
    }

    // MARK: - Connection Recommendations

    func generateRecommendations() async {
        guard let appState = appState, let engine = appState.relationshipEngine else {
            await MainActor.run { errorMessage = "Configure your API key in Settings first." }
            return
        }

        await MainActor.run { isGeneratingRecommendations = true; errorMessage = nil }

        do {
            let suggestions = try await engine.generateConnectionRecommendations(
                contacts: appState.appData.contacts,
                goals: appState.appData.goals,
                triggerEvents: appState.appData.triggerEvents,
                userProfile: appState.appData.userProfile
            )
            await MainActor.run {
                self.connectionSuggestions = suggestions
                self.isGeneratingRecommendations = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isGeneratingRecommendations = false
            }
        }
    }

    // MARK: - Save Trigger Events

    func saveTriggerEvent(_ suggestion: TriggerEventSuggestion) {
        guard let appState = appState else { return }

        let triggerType = TriggerEventType.allCases.first {
            $0.rawValue.lowercased() == suggestion.type.lowercased()
        } ?? .other

        let priority = Priority.allCases.first {
            $0.rawValue.lowercased() == suggestion.priority.lowercased()
        } ?? .medium

        let event = TriggerEvent(
            type: triggerType,
            title: suggestion.title,
            description: suggestion.description,
            suggestedAction: suggestion.suggestedAction,
            priority: priority
        )

        appState.addTriggerEvent(event)
    }

    // MARK: - Save Recommendations

    func saveRecommendation(_ suggestion: ConnectionRecommendationSuggestion) {
        guard let appState = appState else { return }

        let rec = ConnectionRecommendation(
            recommendedContactName: suggestion.recommendedContactName,
            targetContactName: suggestion.targetContactName,
            reason: suggestion.reason,
            timingRationale: suggestion.timingRationale,
            introductionPath: suggestion.introductionPath,
            priorityScore: suggestion.priorityScore
        )

        appState.addRecommendation(rec)
    }
}
