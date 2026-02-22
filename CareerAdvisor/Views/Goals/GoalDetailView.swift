import SwiftUI

struct GoalDetailView: View {
    @EnvironmentObject var appState: AppState
    @State var goal: Goal
    @State private var showingEditor = false
    @State private var newMilestone = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                headerSection
                detailsSection
                milestonesSection
            }
            .padding()
        }
        .navigationTitle(goal.title)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Edit") {
                    showingEditor = true
                }
            }
        }
        .sheet(isPresented: $showingEditor) {
            GoalEditorView(mode: .edit(goal))
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(goal.type.rawValue)
                    .font(.subheadline)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.blue.opacity(0.15))
                    .foregroundColor(.blue)
                    .cornerRadius(8)

                Text(goal.priority.rawValue)
                    .font(.subheadline)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.forPriority(goal.priority).opacity(0.15))
                    .foregroundColor(Color.forPriority(goal.priority))
                    .cornerRadius(8)

                Text(goal.status.rawValue)
                    .font(.subheadline)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.gray.opacity(0.15))
                    .cornerRadius(8)
            }

            Text(goal.description)
                .font(.body)
                .foregroundColor(.secondary)

            if let targetDate = goal.targetDate {
                HStack {
                    Image(systemName: "calendar")
                    Text("Target: \(targetDate.shortFormatted)")
                }
                .font(.subheadline)
                .foregroundColor(.secondary)
            }

            Text("Created \(goal.createdAt.relativeDescription)")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .cardStyle()
    }

    private var detailsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Status")
                .sectionHeaderStyle()

            Picker("Status", selection: $goal.status) {
                ForEach(GoalStatus.allCases, id: \.self) { status in
                    Text(status.rawValue).tag(status)
                }
            }
            .pickerStyle(.segmented)
            .onChange(of: goal.status) { _, _ in
                appState.updateGoal(goal)
            }
        }
    }

    private var milestonesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Milestones")
                .sectionHeaderStyle()

            ForEach(Array(goal.milestones.enumerated()), id: \.element.id) { index, milestone in
                HStack {
                    Button {
                        goal.milestones[index].isCompleted.toggle()
                        if goal.milestones[index].isCompleted {
                            goal.milestones[index].completedAt = Date()
                        } else {
                            goal.milestones[index].completedAt = nil
                        }
                        appState.updateGoal(goal)
                    } label: {
                        Image(systemName: milestone.isCompleted ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(milestone.isCompleted ? .green : .gray)
                    }

                    Text(milestone.title)
                        .strikethrough(milestone.isCompleted)
                        .foregroundColor(milestone.isCompleted ? .secondary : .primary)

                    Spacer()

                    if let completed = milestone.completedAt {
                        Text(completed.relativeDescription)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.vertical, 4)
            }

            HStack {
                TextField("Add milestone...", text: $newMilestone)
                    .textFieldStyle(.roundedBorder)

                Button {
                    guard !newMilestone.isEmpty else { return }
                    goal.milestones.append(Milestone(title: newMilestone))
                    newMilestone = ""
                    appState.updateGoal(goal)
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                }
                .disabled(newMilestone.isEmpty)
            }
        }
        .cardStyle()
    }
}

// MARK: - Goal Editor

enum GoalEditorMode {
    case add
    case edit(Goal)
}

struct GoalEditorView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss

    let mode: GoalEditorMode

    @State private var title = ""
    @State private var description = ""
    @State private var type: GoalType = .role
    @State private var priority: Priority = .medium
    @State private var hasTargetDate = false
    @State private var targetDate = Date().addingTimeInterval(90 * 86400)

    var isEditing: Bool {
        if case .edit = mode { return true }
        return false
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Goal Details") {
                    TextField("Title", text: $title)
                    TextField("Description", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section("Classification") {
                    Picker("Type", selection: $type) {
                        ForEach(GoalType.allCases, id: \.self) { t in
                            Text(t.rawValue).tag(t)
                        }
                    }

                    Picker("Priority", selection: $priority) {
                        ForEach(Priority.allCases, id: \.self) { p in
                            Text(p.rawValue).tag(p)
                        }
                    }
                }

                Section("Timeline") {
                    Toggle("Set Target Date", isOn: $hasTargetDate)
                    if hasTargetDate {
                        DatePicker("Target", selection: $targetDate, displayedComponents: .date)
                    }
                }
            }
            .navigationTitle(isEditing ? "Edit Goal" : "New Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveGoal()
                        dismiss()
                    }
                    .disabled(title.isEmpty)
                }
            }
            .onAppear {
                if case .edit(let goal) = mode {
                    title = goal.title
                    description = goal.description
                    type = goal.type
                    priority = goal.priority
                    hasTargetDate = goal.targetDate != nil
                    targetDate = goal.targetDate ?? Date().addingTimeInterval(90 * 86400)
                }
            }
        }
    }

    private func saveGoal() {
        switch mode {
        case .add:
            let goal = Goal(
                title: title,
                description: description,
                type: type,
                targetDate: hasTargetDate ? targetDate : nil,
                priority: priority
            )
            appState.addGoal(goal)

        case .edit(var goal):
            goal.title = title
            goal.description = description
            goal.type = type
            goal.targetDate = hasTargetDate ? targetDate : nil
            goal.priority = priority
            appState.updateGoal(goal)
        }
    }
}
