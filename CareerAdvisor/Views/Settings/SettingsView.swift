import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @State private var showingExport = false
    @State private var showingDeleteConfirm = false
    @State private var apiKey = ""

    var body: some View {
        NavigationStack {
            Form {
                apiKeySection
                profileSection
                compensationSection
                skillsSection
                preferencesSection
                dataSection
                aboutSection
            }
            .navigationTitle("Settings")
            .onAppear {
                apiKey = appState.settings.apiKey
            }
        }
    }

    // MARK: - API Key

    private var apiKeySection: some View {
        Section {
            SecureField("Anthropic API Key", text: $apiKey)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .onChange(of: apiKey) { _, newValue in
                    appState.updateAPIKey(newValue)
                }

            if appState.hasAPIKey {
                Label("API key configured", systemImage: "checkmark.circle.fill")
                    .foregroundColor(.green)
                    .font(.caption)
            } else {
                Label("Required for AI features", systemImage: "exclamationmark.triangle")
                    .foregroundColor(.orange)
                    .font(.caption)
            }
        } header: {
            Text("API Configuration")
        } footer: {
            Text("Your API key is stored locally on your device and sent directly to the Anthropic API.")
        }
    }

    // MARK: - Profile

    private var profileSection: some View {
        Section("Profile") {
            TextField("Name", text: $appState.appData.userProfile.name)
                .onChange(of: appState.appData.userProfile.name) { _, _ in appState.save() }

            TextField("Current Title", text: $appState.appData.userProfile.currentTitle)
                .onChange(of: appState.appData.userProfile.currentTitle) { _, _ in appState.save() }

            TextField("Current Organization", text: $appState.appData.userProfile.currentOrganization)
                .onChange(of: appState.appData.userProfile.currentOrganization) { _, _ in appState.save() }

            TextField("Industry", text: $appState.appData.userProfile.industry)
                .onChange(of: appState.appData.userProfile.industry) { _, _ in appState.save() }

            Stepper(
                "Experience: \(appState.appData.userProfile.yearsOfExperience) years",
                value: $appState.appData.userProfile.yearsOfExperience,
                in: 0...50
            )
            .onChange(of: appState.appData.userProfile.yearsOfExperience) { _, _ in appState.save() }

            TextField("Bio", text: $appState.appData.userProfile.bio, axis: .vertical)
                .lineLimit(3...6)
                .onChange(of: appState.appData.userProfile.bio) { _, _ in appState.save() }
        }
    }

    // MARK: - Compensation

    private var compensationSection: some View {
        Section("Current Compensation") {
            CompensationField(
                label: "Base Salary",
                value: $appState.appData.userProfile.currentCompensation.baseSalary
            )

            CompensationField(
                label: "Annual Bonus",
                value: $appState.appData.userProfile.currentCompensation.bonus
            )

            CompensationField(
                label: "Equity (Total Grant)",
                value: $appState.appData.userProfile.currentCompensation.equity
            )

            Stepper(
                "Vesting: \(appState.appData.userProfile.currentCompensation.equityVestingYears) years",
                value: $appState.appData.userProfile.currentCompensation.equityVestingYears,
                in: 1...6
            )

            TextField("Other Benefits", text: $appState.appData.userProfile.currentCompensation.otherBenefits)

            HStack {
                Text("Total Annual")
                    .fontWeight(.medium)
                Spacer()
                Text(appState.appData.userProfile.currentCompensation.totalAnnual.currencyFormatted)
                    .fontWeight(.bold)
            }
        }
    }

    // MARK: - Skills

    private var skillsSection: some View {
        Section("Skills & Interests") {
            TagEditor(
                title: "Skills",
                tags: $appState.appData.userProfile.skills,
                onUpdate: { appState.save() }
            )

            TagEditor(
                title: "Interests",
                tags: $appState.appData.userProfile.interests,
                onUpdate: { appState.save() }
            )
        }
    }

    // MARK: - Preferences

    private var preferencesSection: some View {
        Section("Preferences") {
            Toggle("Enable Notifications", isOn: $appState.settings.enableNotifications)
                .onChange(of: appState.settings.enableNotifications) { _, _ in appState.save() }

            Picker("Theme", selection: $appState.settings.theme) {
                ForEach(AppTheme.allCases, id: \.self) { theme in
                    Text(theme.rawValue).tag(theme)
                }
            }
            .onChange(of: appState.settings.theme) { _, _ in appState.save() }
        }
    }

    // MARK: - Data Management

    private var dataSection: some View {
        Section("Data Management") {
            HStack {
                Text("Contacts")
                Spacer()
                Text("\(appState.appData.contacts.count)")
                    .foregroundColor(.secondary)
            }
            HStack {
                Text("Goals")
                Spacer()
                Text("\(appState.appData.goals.count)")
                    .foregroundColor(.secondary)
            }
            HStack {
                Text("Scenarios")
                Spacer()
                Text("\(appState.appData.scenarios.count)")
                    .foregroundColor(.secondary)
            }

            Button("Export Data") {
                showingExport = true
            }

            Button("Delete All Data", role: .destructive) {
                showingDeleteConfirm = true
            }
        }
        .alert("Delete All Data?", isPresented: $showingDeleteConfirm) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                appState.appData = AppData()
                appState.save()
            }
        } message: {
            Text("This will permanently delete all your goals, contacts, scenarios, and other data. This action cannot be undone.")
        }
    }

    // MARK: - About

    private var aboutSection: some View {
        Section("About") {
            HStack {
                Text("Version")
                Spacer()
                Text("1.0.0")
                    .foregroundColor(.secondary)
            }

            HStack {
                Text("AI Model")
                Spacer()
                Text("Claude Opus 4.6")
                    .foregroundColor(.secondary)
            }
        }
    }
}

// MARK: - Supporting Components

struct CompensationField: View {
    let label: String
    @Binding var value: Double
    @State private var text = ""

    var body: some View {
        HStack {
            Text(label)
            Spacer()
            TextField("$0", text: $text)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 120)
                .onChange(of: text) { _, newValue in
                    value = Double(newValue) ?? 0
                }
                .onAppear {
                    text = value > 0 ? "\(Int(value))" : ""
                }
        }
    }
}

struct TagEditor: View {
    let title: String
    @Binding var tags: [String]
    let onUpdate: () -> Void

    @State private var newTag = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)

            FlowLayout(spacing: 8) {
                ForEach(tags, id: \.self) { tag in
                    HStack(spacing: 4) {
                        Text(tag)
                        Button {
                            tags.removeAll { $0 == tag }
                            onUpdate()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.caption2)
                        }
                    }
                    .font(.caption)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.blue.opacity(0.1))
                    .foregroundColor(.blue)
                    .cornerRadius(12)
                }
            }

            HStack {
                TextField("Add \(title.lowercased())...", text: $newTag)
                    .textFieldStyle(.roundedBorder)

                Button {
                    guard !newTag.isEmpty else { return }
                    tags.append(newTag)
                    newTag = ""
                    onUpdate()
                } label: {
                    Image(systemName: "plus.circle.fill")
                }
                .disabled(newTag.isEmpty)
            }
        }
    }
}
