import SwiftUI

struct GoalsView: View {
    @EnvironmentObject var appState: AppState
    @State private var showingAddGoal = false
    @State private var selectedFilter: GoalStatus? = .active

    var filteredGoals: [Goal] {
        if let filter = selectedFilter {
            return appState.appData.goals.filter { $0.status == filter }
        }
        return appState.appData.goals
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                filterPicker
                goalsList
            }
            .navigationTitle("Career Goals")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddGoal = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showingAddGoal) {
                GoalEditorView(mode: .add)
            }
        }
    }

    private var filterPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(title: "All", isSelected: selectedFilter == nil) {
                    selectedFilter = nil
                }
                ForEach(GoalStatus.allCases, id: \.self) { status in
                    FilterChip(title: status.rawValue, isSelected: selectedFilter == status) {
                        selectedFilter = status
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
    }

    private var goalsList: some View {
        List {
            if filteredGoals.isEmpty {
                ContentUnavailableView(
                    "No Goals",
                    systemImage: "target",
                    description: Text("Tap + to add your first career goal")
                )
            } else {
                ForEach(filteredGoals) { goal in
                    NavigationLink {
                        GoalDetailView(goal: goal)
                    } label: {
                        GoalListRow(goal: goal)
                    }
                }
                .onDelete { offsets in
                    let goalsToDelete = offsets.map { filteredGoals[$0] }
                    for goal in goalsToDelete {
                        if let index = appState.appData.goals.firstIndex(where: { $0.id == goal.id }) {
                            appState.appData.goals.remove(at: index)
                        }
                    }
                    appState.save()
                }
            }
        }
        .listStyle(.insetGrouped)
    }
}

struct GoalListRow: View {
    let goal: Goal

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: iconForGoalType(goal.type))
                .font(.title3)
                .foregroundColor(Color.forPriority(goal.priority))
                .frame(width: 36)

            VStack(alignment: .leading, spacing: 4) {
                Text(goal.title)
                    .font(.headline)

                Text(goal.description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)

                HStack(spacing: 12) {
                    Label(goal.type.rawValue, systemImage: "tag")
                    Label(goal.priority.rawValue, systemImage: "flag")
                    if let target = goal.targetDate {
                        Label(target.shortFormatted, systemImage: "calendar")
                    }
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    private func iconForGoalType(_ type: GoalType) -> String {
        switch type {
        case .role: return "briefcase"
        case .organization: return "building.2"
        case .skill: return "star"
        case .network: return "person.3"
        case .compensation: return "dollarsign.circle"
        case .leadership: return "crown"
        }
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.blue : Color(.secondarySystemBackground))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(20)
        }
    }
}
