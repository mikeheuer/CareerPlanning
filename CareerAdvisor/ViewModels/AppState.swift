import Foundation
import SwiftUI

// MARK: - App State

/// Central state manager for the application.
/// Holds all data and provides the Claude API service and engines.
class AppState: ObservableObject {
    @Published var appData: AppData
    @Published var settings: AppSettings
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let persistence = PersistenceService.shared

    var apiService: ClaudeAPIService? {
        guard !settings.apiKey.isEmpty else { return nil }
        return ClaudeAPIService(apiKey: settings.apiKey)
    }

    var relationshipEngine: RelationshipGraphEngine? {
        apiService.map { RelationshipGraphEngine(apiService: $0) }
    }

    var scenarioEngine: ScenarioPlanningEngine? {
        apiService.map { ScenarioPlanningEngine(apiService: $0) }
    }

    var hasAPIKey: Bool {
        !settings.apiKey.isEmpty
    }

    init() {
        self.settings = PersistenceService.shared.loadSettings()
        self.appData = PersistenceService.shared.loadAppData()
    }

    func save() {
        do {
            try persistence.saveAppData(appData)
            try persistence.saveSettings(settings)
        } catch {
            errorMessage = "Failed to save: \(error.localizedDescription)"
        }
    }

    func updateAPIKey(_ key: String) {
        settings.apiKey = key
        save()
    }

    // MARK: - Goal Operations

    func addGoal(_ goal: Goal) {
        appData.goals.append(goal)
        save()
    }

    func updateGoal(_ goal: Goal) {
        if let index = appData.goals.firstIndex(where: { $0.id == goal.id }) {
            appData.goals[index] = goal
            save()
        }
    }

    func deleteGoal(at offsets: IndexSet) {
        appData.goals.remove(atOffsets: offsets)
        save()
    }

    // MARK: - Contact Operations

    func addContact(_ contact: Contact) {
        appData.contacts.append(contact)
        save()
    }

    func updateContact(_ contact: Contact) {
        if let index = appData.contacts.firstIndex(where: { $0.id == contact.id }) {
            appData.contacts[index] = contact
            save()
        }
    }

    func deleteContact(at offsets: IndexSet) {
        appData.contacts.remove(atOffsets: offsets)
        save()
    }

    // MARK: - Organization Operations

    func addOrganization(_ org: Organization) {
        appData.organizations.append(org)
        save()
    }

    func updateOrganization(_ org: Organization) {
        if let index = appData.organizations.firstIndex(where: { $0.id == org.id }) {
            appData.organizations[index] = org
            save()
        }
    }

    // MARK: - Scenario Operations

    func addScenario(_ scenario: Scenario) {
        appData.scenarios.append(scenario)
        save()
    }

    func updateScenario(_ scenario: Scenario) {
        if let index = appData.scenarios.firstIndex(where: { $0.id == scenario.id }) {
            appData.scenarios[index] = scenario
            save()
        }
    }

    func deleteScenario(at offsets: IndexSet) {
        appData.scenarios.remove(atOffsets: offsets)
        save()
    }

    // MARK: - Trigger Event Operations

    func addTriggerEvent(_ event: TriggerEvent) {
        appData.triggerEvents.append(event)
        save()
    }

    // MARK: - Recommendation Operations

    func addRecommendation(_ rec: ConnectionRecommendation) {
        appData.recommendations.append(rec)
        save()
    }

    func updateRecommendation(_ rec: ConnectionRecommendation) {
        if let index = appData.recommendations.firstIndex(where: { $0.id == rec.id }) {
            appData.recommendations[index] = rec
            save()
        }
    }
}
