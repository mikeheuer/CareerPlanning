import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    profileHeader
                    statsGrid
                    activeGoalsSection
                    recentRecommendationsSection
                    triggerEventsSection
                    pendingScenariosSection
                }
                .padding()
            }
            .navigationTitle("Dashboard")
        }
    }

    // MARK: - Profile Header

    private var profileHeader: some View {
        HStack(spacing: 16) {
            Circle()
                .fill(Color.blue.gradient)
                .frame(width: 60, height: 60)
                .overlay {
                    Text(appState.appData.userProfile.name.initials)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }

            VStack(alignment: .leading, spacing: 4) {
                if appState.appData.userProfile.name.isEmpty {
                    Text("Set up your profile")
                        .font(.headline)
                    Text("Go to Settings to get started")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                } else {
                    Text(appState.appData.userProfile.name)
                        .font(.headline)
                    Text("\(appState.appData.userProfile.currentTitle) at \(appState.appData.userProfile.currentOrganization)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()
        }
        .cardStyle()
    }

    // MARK: - Stats Grid

    private var statsGrid: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible()),
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 12) {
            StatCard(
                title: "Goals",
                value: "\(appState.appData.goals.filter { $0.status == .active }.count)",
                icon: "target",
                color: .blue
            )
            StatCard(
                title: "Contacts",
                value: "\(appState.appData.contacts.count)",
                icon: "person.2",
                color: .green
            )
            StatCard(
                title: "Alerts",
                value: "\(appState.appData.triggerEvents.filter { !$0.isActedUpon }.count)",
                icon: "bell",
                color: .orange
            )
            StatCard(
                title: "Scenarios",
                value: "\(appState.appData.scenarios.count)",
                icon: "arrow.triangle.branch",
                color: .purple
            )
        }
    }

    // MARK: - Active Goals

    private var activeGoalsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Active Goals")
                    .sectionHeaderStyle()
                Spacer()
                NavigationLink("See All") {
                    GoalsView()
                }
                .font(.subheadline)
            }

            if appState.appData.goals.filter({ $0.status == .active }).isEmpty {
                EmptyStateCard(
                    icon: "target",
                    message: "No active goals yet",
                    suggestion: "Set your career goals to get personalized intelligence"
                )
            } else {
                ForEach(appState.appData.goals.filter({ $0.status == .active }).prefix(3)) { goal in
                    GoalRowCard(goal: goal)
                }
            }
        }
    }

    // MARK: - Recent Recommendations

    private var recentRecommendationsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Connection Recommendations")
                    .sectionHeaderStyle()
                Spacer()
            }

            if appState.appData.recommendations.filter({ $0.status == .pending }).isEmpty {
                EmptyStateCard(
                    icon: "person.badge.plus",
                    message: "No recommendations yet",
                    suggestion: "Add contacts and goals, then analyze your network"
                )
            } else {
                ForEach(appState.appData.recommendations.filter({ $0.status == .pending }).prefix(3)) { rec in
                    RecommendationRowCard(recommendation: rec)
                }
            }
        }
    }

    // MARK: - Trigger Events

    private var triggerEventsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Trigger Events")
                    .sectionHeaderStyle()
                Spacer()
            }

            if appState.appData.triggerEvents.filter({ !$0.isActedUpon }).isEmpty {
                EmptyStateCard(
                    icon: "bolt",
                    message: "No trigger events detected",
                    suggestion: "Use the Network tab to scan for opportunities"
                )
            } else {
                ForEach(appState.appData.triggerEvents.filter({ !$0.isActedUpon }).prefix(3)) { event in
                    TriggerEventRowCard(event: event)
                }
            }
        }
    }

    // MARK: - Pending Scenarios

    private var pendingScenariosSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Scenarios")
                    .sectionHeaderStyle()
                Spacer()
                NavigationLink("See All") {
                    ScenariosView()
                }
                .font(.subheadline)
            }

            if appState.appData.scenarios.isEmpty {
                EmptyStateCard(
                    icon: "arrow.triangle.branch",
                    message: "No scenarios created",
                    suggestion: "Create a scenario to evaluate a career opportunity"
                )
            } else {
                ForEach(appState.appData.scenarios.prefix(2)) { scenario in
                    ScenarioRowCard(scenario: scenario)
                }
            }
        }
    }
}

// MARK: - Supporting Components

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

struct EmptyStateCard: View {
    let icon: String
    let message: String
    let suggestion: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title)
                .foregroundColor(.secondary)
            Text(message)
                .font(.subheadline)
                .fontWeight(.medium)
            Text(suggestion)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

struct GoalRowCard: View {
    let goal: Goal

    var body: some View {
        HStack {
            Circle()
                .fill(Color.forPriority(goal.priority).opacity(0.2))
                .frame(width: 40, height: 40)
                .overlay {
                    Image(systemName: "target")
                        .foregroundColor(Color.forPriority(goal.priority))
                }

            VStack(alignment: .leading, spacing: 2) {
                Text(goal.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(goal.type.rawValue)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Text(goal.priority.rawValue)
                .font(.caption2)
                .fontWeight(.medium)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.forPriority(goal.priority).opacity(0.15))
                .foregroundColor(Color.forPriority(goal.priority))
                .cornerRadius(6)
        }
        .cardStyle()
    }
}

struct RecommendationRowCard: View {
    let recommendation: ConnectionRecommendation

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "person.badge.plus")
                    .foregroundColor(.blue)
                Text("Connect \(recommendation.recommendedContactName) with \(recommendation.targetContactName)")
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            Text(recommendation.reason)
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(2)
            HStack {
                Image(systemName: "clock")
                    .font(.caption2)
                Text(recommendation.timingRationale)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
        }
        .cardStyle()
    }
}

struct TriggerEventRowCard: View {
    let event: TriggerEvent

    var body: some View {
        HStack {
            Circle()
                .fill(Color.forPriority(event.priority).opacity(0.2))
                .frame(width: 40, height: 40)
                .overlay {
                    Image(systemName: "bolt.fill")
                        .foregroundColor(Color.forPriority(event.priority))
                }

            VStack(alignment: .leading, spacing: 2) {
                Text(event.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(event.suggestedAction)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            Text(event.detectedDate.relativeDescription)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .cardStyle()
    }
}

struct ScenarioRowCard: View {
    let scenario: Scenario

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(scenario.title.isEmpty ? "\(scenario.targetRole) at \(scenario.targetOrganization)" : scenario.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(scenario.status.rawValue)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            if scenario.confidenceScore > 0 {
                Text("\(Int(scenario.confidenceScore))%")
                    .font(.headline)
                    .foregroundColor(Color.forProbability(scenario.confidenceScore / 100))
            }
        }
        .cardStyle()
    }
}
