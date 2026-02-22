import Foundation
import SwiftUI

// MARK: - Scenario View Model

class ScenarioViewModel: ObservableObject {
    @Published var analysisResult: ScenarioAnalysisResult?
    @Published var compensationAnalysis: DetailedCompensationAnalysis?
    @Published var stressTestResults: [StressTestResultResponse] = []
    @Published var trajectoryTree: TrajectoryTreeResponse?
    @Published var followUpResponse: String = ""
    @Published var isAnalyzing = false
    @Published var isAnalyzingComp = false
    @Published var isStressTesting = false
    @Published var isBuildingTrajectory = false
    @Published var isAskingFollowUp = false
    @Published var errorMessage: String?

    private weak var appState: AppState?

    init(appState: AppState) {
        self.appState = appState
    }

    // MARK: - Full Scenario Analysis

    func runFullAnalysis(scenario: Scenario) async {
        guard let appState = appState, let engine = appState.scenarioEngine else {
            await MainActor.run { errorMessage = "Configure your API key in Settings first." }
            return
        }

        await MainActor.run { isAnalyzing = true; errorMessage = nil }

        do {
            let result = try await engine.analyzeScenario(
                scenario: scenario,
                userProfile: appState.appData.userProfile,
                goals: appState.appData.goals
            )

            await MainActor.run {
                self.analysisResult = result
                self.isAnalyzing = false

                // Update the scenario with results
                var updated = scenario
                updated.compensationAnalysis = result.compensationAnalysis
                updated.orgDynamicsAnalysis = result.orgDynamicsAnalysis
                updated.marketTrendsAnalysis = result.marketTrendsAnalysis
                updated.overallRecommendation = result.overallRecommendation
                updated.confidenceScore = result.confidenceScore
                updated.status = .complete
                appState.updateScenario(updated)
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isAnalyzing = false
            }
        }
    }

    // MARK: - Compensation Analysis

    func analyzeCompensation(scenario: Scenario) async {
        guard let appState = appState, let engine = appState.scenarioEngine else {
            await MainActor.run { errorMessage = "Configure your API key in Settings first." }
            return
        }

        await MainActor.run { isAnalyzingComp = true; errorMessage = nil }

        do {
            let result = try await engine.analyzeCompensation(
                current: scenario.currentCompensation,
                offered: scenario.offeredCompensation,
                role: scenario.targetRole,
                organization: scenario.targetOrganization,
                industry: appState.appData.userProfile.industry,
                yearsExperience: appState.appData.userProfile.yearsOfExperience
            )

            await MainActor.run {
                self.compensationAnalysis = result
                self.isAnalyzingComp = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isAnalyzingComp = false
            }
        }
    }

    // MARK: - Stress Testing

    func stressTest(scenario: Scenario, customAssumptions: [String] = []) async {
        guard let appState = appState, let engine = appState.scenarioEngine else {
            await MainActor.run { errorMessage = "Configure your API key in Settings first." }
            return
        }

        await MainActor.run { isStressTesting = true; errorMessage = nil }

        do {
            let results = try await engine.stressTestScenario(
                scenario: scenario,
                userProfile: appState.appData.userProfile,
                customAssumptions: customAssumptions
            )

            await MainActor.run {
                self.stressTestResults = results
                self.isStressTesting = false

                // Save stress test results to the scenario
                var updated = scenario
                updated.stressTestResults = results.map { result in
                    let impact = StressImpact.allCases.first {
                        $0.rawValue.lowercased() == result.impact.lowercased()
                    } ?? .moderate

                    return StressTestResult(
                        assumption: result.assumption,
                        originalValue: result.originalValue,
                        stressedValue: result.stressedValue,
                        impact: impact,
                        explanation: result.explanation,
                        mitigationStrategy: result.mitigationStrategy
                    )
                }
                appState.updateScenario(updated)
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isStressTesting = false
            }
        }
    }

    // MARK: - Trajectory Tree

    func buildTrajectoryTree(scenario: Scenario) async {
        guard let appState = appState, let engine = appState.scenarioEngine else {
            await MainActor.run { errorMessage = "Configure your API key in Settings first." }
            return
        }

        await MainActor.run { isBuildingTrajectory = true; errorMessage = nil }

        do {
            let result = try await engine.buildTrajectoryTree(
                startingRole: scenario.targetRole,
                organization: scenario.targetOrganization,
                industry: appState.appData.userProfile.industry,
                yearsExperience: appState.appData.userProfile.yearsOfExperience,
                skills: appState.appData.userProfile.skills,
                goals: appState.appData.goals.filter { $0.status == .active }
            )

            await MainActor.run {
                self.trajectoryTree = result
                self.isBuildingTrajectory = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isBuildingTrajectory = false
            }
        }
    }

    // MARK: - Follow-up Questions

    func askFollowUp(scenario: Scenario, question: String) async {
        guard let appState = appState, let engine = appState.scenarioEngine else {
            await MainActor.run { errorMessage = "Configure your API key in Settings first." }
            return
        }

        let previousAnalysis = analysisResult.map {
            "Compensation: \($0.compensationAnalysis.insights.joined(separator: ". ")). " +
            "Recommendation: \($0.overallRecommendation). " +
            "Risks: \($0.keyRisks.joined(separator: ", ")). " +
            "Opportunities: \($0.keyOpportunities.joined(separator: ", "))."
        } ?? scenario.overallRecommendation

        await MainActor.run { isAskingFollowUp = true; errorMessage = nil }

        do {
            let response = try await engine.askFollowUp(
                scenario: scenario,
                previousAnalysis: previousAnalysis,
                question: question,
                userProfile: appState.appData.userProfile
            )

            await MainActor.run {
                self.followUpResponse = response
                self.isAskingFollowUp = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isAskingFollowUp = false
            }
        }
    }

    func reset() {
        analysisResult = nil
        compensationAnalysis = nil
        stressTestResults = []
        trajectoryTree = nil
        followUpResponse = ""
        errorMessage = nil
    }
}
