import SwiftUI

struct ScenarioBuilderView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss

    @State private var title = ""
    @State private var targetOrganization = ""
    @State private var targetRole = ""

    // Current Compensation
    @State private var currentBase = ""
    @State private var currentBonus = ""
    @State private var currentEquity = ""
    @State private var currentVesting = 4

    // Offered Compensation
    @State private var offeredBase = ""
    @State private var offeredBonus = ""
    @State private var offeredEquity = ""
    @State private var offeredVesting = 4

    @State private var useProfileComp = true

    var body: some View {
        NavigationStack {
            Form {
                Section("Opportunity") {
                    TextField("Scenario Title (optional)", text: $title)
                    TextField("Target Organization", text: $targetOrganization)
                    TextField("Target Role", text: $targetRole)
                }

                Section("Current Compensation") {
                    Toggle("Use Profile Compensation", isOn: $useProfileComp)

                    if !useProfileComp {
                        CurrencyField(label: "Base Salary", value: $currentBase)
                        CurrencyField(label: "Annual Bonus", value: $currentBonus)
                        CurrencyField(label: "Equity (total grant)", value: $currentEquity)
                        Stepper("Vesting: \(currentVesting) years", value: $currentVesting, in: 1...6)
                    } else {
                        let comp = appState.appData.userProfile.currentCompensation
                        HStack {
                            Text("Total Annual")
                            Spacer()
                            Text(comp.totalAnnual.currencyFormatted)
                                .foregroundColor(.secondary)
                        }
                    }
                }

                Section("Offered Compensation") {
                    CurrencyField(label: "Base Salary", value: $offeredBase)
                    CurrencyField(label: "Annual Bonus", value: $offeredBonus)
                    CurrencyField(label: "Equity (total grant)", value: $offeredEquity)
                    Stepper("Vesting: \(offeredVesting) years", value: $offeredVesting, in: 1...6)
                }

                Section {
                    let offeredTotal = (Double(offeredBase) ?? 0) +
                        (Double(offeredBonus) ?? 0) +
                        (Double(offeredEquity) ?? 0) / Double(offeredVesting)
                    HStack {
                        Text("Offered Total Annual")
                            .fontWeight(.medium)
                        Spacer()
                        Text(offeredTotal.currencyFormatted)
                            .fontWeight(.bold)
                    }
                }
            }
            .navigationTitle("New Scenario")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        createScenario()
                        dismiss()
                    }
                    .disabled(targetOrganization.isEmpty || targetRole.isEmpty)
                }
            }
        }
    }

    private func createScenario() {
        let currentComp: Compensation
        if useProfileComp {
            currentComp = appState.appData.userProfile.currentCompensation
        } else {
            currentComp = Compensation(
                baseSalary: Double(currentBase) ?? 0,
                bonus: Double(currentBonus) ?? 0,
                equity: Double(currentEquity) ?? 0,
                equityVestingYears: currentVesting
            )
        }

        let offeredComp = Compensation(
            baseSalary: Double(offeredBase) ?? 0,
            bonus: Double(offeredBonus) ?? 0,
            equity: Double(offeredEquity) ?? 0,
            equityVestingYears: offeredVesting
        )

        let scenario = Scenario(
            title: title.isEmpty ? "\(targetRole) at \(targetOrganization)" : title,
            targetOrganization: targetOrganization,
            targetRole: targetRole,
            currentCompensation: currentComp,
            offeredCompensation: offeredComp
        )

        appState.addScenario(scenario)
    }
}

struct CurrencyField: View {
    let label: String
    @Binding var value: String

    var body: some View {
        HStack {
            Text(label)
            Spacer()
            TextField("$0", text: $value)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 120)
        }
    }
}
