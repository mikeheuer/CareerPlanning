import SwiftUI

struct ScenariosView: View {
    @EnvironmentObject var appState: AppState
    @State private var showingBuilder = false

    var body: some View {
        NavigationStack {
            List {
                if appState.appData.scenarios.isEmpty {
                    ContentUnavailableView(
                        "No Scenarios",
                        systemImage: "arrow.triangle.branch",
                        description: Text("Create a scenario to evaluate a career opportunity")
                    )
                } else {
                    ForEach(appState.appData.scenarios) { scenario in
                        NavigationLink {
                            ScenarioDetailView(scenario: scenario)
                        } label: {
                            ScenarioListRow(scenario: scenario)
                        }
                    }
                    .onDelete { offsets in
                        appState.deleteScenario(at: offsets)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Scenarios")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingBuilder = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showingBuilder) {
                ScenarioBuilderView()
            }
        }
    }
}

struct ScenarioListRow: View {
    let scenario: Scenario

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(scenario.title.isEmpty ? "\(scenario.targetRole) at \(scenario.targetOrganization)" : scenario.title)
                    .font(.headline)
                Spacer()
                StatusBadge(status: scenario.status)
            }

            HStack(spacing: 16) {
                VStack(alignment: .leading) {
                    Text("Current")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(scenario.currentCompensation.totalAnnual.currencyFormatted)
                        .font(.subheadline)
                        .fontWeight(.medium)
                }

                Image(systemName: "arrow.right")
                    .foregroundColor(.secondary)

                VStack(alignment: .leading) {
                    Text("Offered")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(scenario.offeredCompensation.totalAnnual.currencyFormatted)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(
                            scenario.offeredCompensation.totalAnnual > scenario.currentCompensation.totalAnnual
                            ? .green : .red
                        )
                }

                Spacer()

                if scenario.confidenceScore > 0 {
                    VStack {
                        Text("Confidence")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(Int(scenario.confidenceScore))%")
                            .font(.headline)
                            .foregroundColor(Color.forProbability(scenario.confidenceScore / 100))
                    }
                }
            }

            Text("Created \(scenario.createdAt.relativeDescription)")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

struct StatusBadge: View {
    let status: ScenarioStatus

    var color: Color {
        switch status {
        case .draft: return .gray
        case .analyzing: return .orange
        case .complete: return .green
        case .archived: return .secondary
        }
    }

    var body: some View {
        Text(status.rawValue)
            .font(.caption2)
            .fontWeight(.medium)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.15))
            .foregroundColor(color)
            .cornerRadius(6)
    }
}
