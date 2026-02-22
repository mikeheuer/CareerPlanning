import SwiftUI

struct ScenarioDetailView: View {
    @EnvironmentObject var appState: AppState
    @State var scenario: Scenario
    @StateObject private var viewModel: ScenarioViewModel

    @State private var selectedSection = 0
    @State private var followUpQuestion = ""
    @State private var customAssumption = ""
    @State private var customAssumptions: [String] = []

    init(scenario: Scenario) {
        _scenario = State(initialValue: scenario)
        _viewModel = StateObject(wrappedValue: ScenarioViewModel(appState: AppState()))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                headerCard
                actionButtons
                sectionPicker

                switch selectedSection {
                case 0: compensationSection
                case 1: trajectorySection
                case 2: stressTestSection
                case 3: analysisSection
                case 4: followUpSection
                default: EmptyView()
                }
            }
            .padding()
        }
        .navigationTitle(scenario.title)
        .alert("Error", isPresented: .init(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )) {
            Button("OK") { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    // MARK: - Header

    private var headerCard: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading) {
                    Text(scenario.targetRole)
                        .font(.title3)
                        .fontWeight(.bold)
                    Text(scenario.targetOrganization)
                        .font(.subheadline)
                        .foregroundColor(.blue)
                }
                Spacer()
                StatusBadge(status: scenario.status)
            }

            HStack(spacing: 24) {
                CompCard(
                    label: "Current",
                    amount: scenario.currentCompensation.totalAnnual,
                    color: .secondary
                )
                Image(systemName: "arrow.right")
                    .font(.title3)
                    .foregroundColor(.secondary)
                CompCard(
                    label: "Offered",
                    amount: scenario.offeredCompensation.totalAnnual,
                    color: scenario.offeredCompensation.totalAnnual > scenario.currentCompensation.totalAnnual ? .green : .red
                )
            }

            if scenario.confidenceScore > 0 {
                HStack {
                    Text("AI Confidence Score")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("\(Int(scenario.confidenceScore))%")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(Color.forProbability(scenario.confidenceScore / 100))
                }
            }
        }
        .cardStyle()
    }

    // MARK: - Action Buttons

    private var actionButtons: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ActionButton(
                    title: "Full Analysis",
                    icon: "brain",
                    isLoading: viewModel.isAnalyzing
                ) {
                    Task { await viewModel.runFullAnalysis(scenario: scenario) }
                }

                ActionButton(
                    title: "Comp Analysis",
                    icon: "dollarsign.circle",
                    isLoading: viewModel.isAnalyzingComp
                ) {
                    Task { await viewModel.analyzeCompensation(scenario: scenario) }
                }

                ActionButton(
                    title: "Stress Test",
                    icon: "exclamationmark.triangle",
                    isLoading: viewModel.isStressTesting
                ) {
                    Task { await viewModel.stressTest(scenario: scenario, customAssumptions: customAssumptions) }
                }

                ActionButton(
                    title: "Trajectory",
                    icon: "arrow.triangle.branch",
                    isLoading: viewModel.isBuildingTrajectory
                ) {
                    Task { await viewModel.buildTrajectoryTree(scenario: scenario) }
                }
            }
        }
    }

    private var sectionPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                SegmentButton(title: "Compensation", index: 0, selectedIndex: $selectedSection)
                SegmentButton(title: "Trajectory", index: 1, selectedIndex: $selectedSection)
                SegmentButton(title: "Stress Test", index: 2, selectedIndex: $selectedSection)
                SegmentButton(title: "Analysis", index: 3, selectedIndex: $selectedSection)
                SegmentButton(title: "Ask AI", index: 4, selectedIndex: $selectedSection)
            }
        }
    }

    // MARK: - Compensation Section

    private var compensationSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let analysis = viewModel.compensationAnalysis {
                Text("Compensation Analysis")
                    .sectionHeaderStyle()

                Text(analysis.summary)
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                // Year by Year Comparison
                VStack(alignment: .leading, spacing: 8) {
                    Text("Year-by-Year Comparison")
                        .font(.subheadline)
                        .fontWeight(.medium)

                    ForEach(analysis.yearByYearComparison, id: \.year) { year in
                        HStack {
                            Text("Year \(year.year)")
                                .font(.caption)
                                .frame(width: 50, alignment: .leading)
                            VStack(alignment: .leading) {
                                Text("Current: \(year.currentTotal.currencyFormatted)")
                                    .font(.caption)
                                Text("Offered: \(year.offeredTotal.currencyFormatted)")
                                    .font(.caption)
                                    .foregroundColor(year.difference > 0 ? .green : .red)
                            }
                            Spacer()
                            Text(year.difference > 0 ? "+\(year.difference.currencyFormatted)" : year.difference.currencyFormatted)
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(year.difference > 0 ? .green : .red)
                        }
                        Divider()
                    }
                }
                .cardStyle()

                // Equity Analysis
                VStack(alignment: .leading, spacing: 8) {
                    Text("Equity Analysis")
                        .font(.subheadline)
                        .fontWeight(.medium)

                    HStack {
                        Text("Risk Factor")
                        Spacer()
                        Text(analysis.equityAnalysis.riskFactor.capitalized)
                            .fontWeight(.medium)
                            .foregroundColor(Color.forStressImpact(analysis.equityAnalysis.riskFactor))
                    }
                    .font(.subheadline)

                    Text(analysis.equityAnalysis.explanation)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .cardStyle()

                // Market Position
                VStack(alignment: .leading, spacing: 8) {
                    Text("Market Position")
                        .font(.subheadline)
                        .fontWeight(.medium)

                    HStack {
                        Text("Percentile")
                        Spacer()
                        Text("\(analysis.marketPosition.percentile)th")
                            .fontWeight(.bold)
                    }
                    .font(.subheadline)

                    HStack {
                        Text("Median for Role")
                        Spacer()
                        Text(analysis.marketPosition.medianForRole.currencyFormatted)
                    }
                    .font(.subheadline)
                }
                .cardStyle()

                // Negotiation Insights
                if !analysis.negotiationInsights.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Negotiation Insights")
                            .font(.subheadline)
                            .fontWeight(.medium)

                        ForEach(analysis.negotiationInsights, id: \.self) { insight in
                            Label(insight, systemImage: "lightbulb")
                                .font(.caption)
                        }
                    }
                    .cardStyle()
                }

                Text(analysis.recommendation)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(12)

            } else if let result = viewModel.analysisResult {
                CompensationSummaryCard(analysis: result.compensationAnalysis)
            } else {
                EmptyAnalysisCard(
                    title: "Compensation Analysis",
                    description: "Run a compensation analysis to compare current vs. offered packages with market benchmarks."
                )
            }
        }
    }

    // MARK: - Trajectory Section

    private var trajectorySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let tree = viewModel.trajectoryTree {
                Text("Career Trajectory Paths")
                    .sectionHeaderStyle()

                ForEach(Array(tree.trajectories.enumerated()), id: \.offset) { index, path in
                    TrajectoryPathCard(path: path, index: index)
                }

                if !tree.criticalDecisionPoints.isEmpty {
                    Text("Critical Decision Points")
                        .font(.headline)
                        .padding(.top, 8)

                    ForEach(Array(tree.criticalDecisionPoints.enumerated()), id: \.offset) { _, point in
                        DecisionPointCard(point: point)
                    }
                }
            } else {
                EmptyAnalysisCard(
                    title: "Career Trajectory",
                    description: "Build a probability tree of career paths from this starting point."
                )
            }
        }
    }

    // MARK: - Stress Test Section

    private var stressTestSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Custom assumptions input
            VStack(alignment: .leading, spacing: 8) {
                Text("Custom Assumptions to Test")
                    .font(.subheadline)
                    .fontWeight(.medium)

                HStack {
                    TextField("Add assumption...", text: $customAssumption)
                        .textFieldStyle(.roundedBorder)
                    Button {
                        guard !customAssumption.isEmpty else { return }
                        customAssumptions.append(customAssumption)
                        customAssumption = ""
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                    .disabled(customAssumption.isEmpty)
                }

                ForEach(customAssumptions, id: \.self) { assumption in
                    HStack {
                        Text(assumption)
                            .font(.caption)
                        Spacer()
                        Button {
                            customAssumptions.removeAll { $0 == assumption }
                        } label: {
                            Image(systemName: "xmark.circle")
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .cardStyle()

            if !viewModel.stressTestResults.isEmpty {
                Text("Stress Test Results")
                    .sectionHeaderStyle()

                ForEach(Array(viewModel.stressTestResults.enumerated()), id: \.offset) { _, result in
                    StressTestCard(result: result)
                }
            } else if !scenario.stressTestResults.isEmpty {
                Text("Previous Stress Test Results")
                    .sectionHeaderStyle()

                ForEach(scenario.stressTestResults) { result in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(result.assumption)
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Spacer()
                            Text(result.impact.rawValue)
                                .font(.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.forStressImpact(result.impact.rawValue).opacity(0.15))
                                .cornerRadius(6)
                        }
                        Text(result.explanation)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .cardStyle()
                }
            } else {
                EmptyAnalysisCard(
                    title: "Stress Testing",
                    description: "Test your assumptions about this opportunity to identify risks."
                )
            }
        }
    }

    // MARK: - Overall Analysis Section

    private var analysisSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let result = viewModel.analysisResult {
                Text("Overall Recommendation")
                    .sectionHeaderStyle()

                Text(result.overallRecommendation)
                    .font(.subheadline)
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(12)

                if !result.keyRisks.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Key Risks")
                            .font(.headline)
                            .foregroundColor(.red)

                        ForEach(result.keyRisks, id: \.self) { risk in
                            Label(risk, systemImage: "exclamationmark.triangle")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    .cardStyle()
                }

                if !result.keyOpportunities.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Key Opportunities")
                            .font(.headline)
                            .foregroundColor(.green)

                        ForEach(result.keyOpportunities, id: \.self) { opp in
                            Label(opp, systemImage: "star")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    .cardStyle()
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Org Dynamics")
                        .font(.headline)
                    Text(result.orgDynamicsAnalysis)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .cardStyle()

                VStack(alignment: .leading, spacing: 8) {
                    Text("Market Trends")
                        .font(.headline)
                    Text(result.marketTrendsAnalysis)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .cardStyle()

            } else if !scenario.overallRecommendation.isEmpty {
                Text("Previous Analysis")
                    .sectionHeaderStyle()

                Text(scenario.overallRecommendation)
                    .font(.subheadline)
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(12)

                if !scenario.orgDynamicsAnalysis.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Org Dynamics")
                            .font(.headline)
                        Text(scenario.orgDynamicsAnalysis)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .cardStyle()
                }
            } else {
                EmptyAnalysisCard(
                    title: "Full Analysis",
                    description: "Run a full AI analysis to get comprehensive insights about this career move."
                )
            }
        }
    }

    // MARK: - Follow-up Section

    private var followUpSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Ask Follow-up Questions")
                .sectionHeaderStyle()

            HStack {
                TextField("Ask about this scenario...", text: $followUpQuestion, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(2...4)

                Button {
                    let question = followUpQuestion
                    followUpQuestion = ""
                    Task {
                        await viewModel.askFollowUp(scenario: scenario, question: question)
                    }
                } label: {
                    Image(systemName: "paperplane.fill")
                }
                .disabled(followUpQuestion.isEmpty || viewModel.isAskingFollowUp)
            }

            if viewModel.isAskingFollowUp {
                ProgressView("Thinking...")
            }

            if !viewModel.followUpResponse.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("AI Response")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Text(viewModel.followUpResponse)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .cardStyle()
            }
        }
    }
}

// MARK: - Supporting Components

struct CompCard: View {
    let label: String
    let amount: Double
    let color: Color

    var body: some View {
        VStack(alignment: .leading) {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(amount.currencyFormatted)
                .font(.headline)
                .foregroundColor(color)
        }
    }
}

struct ActionButton: View {
    let title: String
    let icon: String
    let isLoading: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                if isLoading {
                    ProgressView()
                        .frame(width: 24, height: 24)
                } else {
                    Image(systemName: icon)
                        .font(.title3)
                }
                Text(title)
                    .font(.caption)
            }
            .frame(width: 90, height: 70)
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
        }
        .disabled(isLoading)
    }
}

struct CompensationSummaryCard: View {
    let analysis: CompensationAnalysis

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Compensation Summary")
                .font(.headline)

            HStack {
                Text("Current Total")
                Spacer()
                Text(analysis.currentTotalComp.currencyFormatted)
            }
            .font(.subheadline)

            HStack {
                Text("Offered Total")
                Spacer()
                Text(analysis.offeredTotalComp.currencyFormatted)
                    .foregroundColor(analysis.offeredTotalComp > analysis.currentTotalComp ? .green : .red)
            }
            .font(.subheadline)

            HStack {
                Text("Market Median")
                Spacer()
                Text(analysis.marketMedian.currencyFormatted)
            }
            .font(.subheadline)
            .foregroundColor(.secondary)

            Divider()

            ForEach(analysis.insights, id: \.self) { insight in
                Label(insight, systemImage: "lightbulb")
                    .font(.caption)
            }
        }
        .cardStyle()
    }
}

struct TrajectoryPathCard: View {
    let path: TrajectoryPath
    let index: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(path.pathName)
                    .font(.headline)
                Spacer()
                Text("\(Int(path.probability * 100))% likely")
                    .font(.caption)
                    .fontWeight(.bold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.forProbability(path.probability).opacity(0.15))
                    .cornerRadius(8)
            }

            ForEach(Array(path.steps.enumerated()), id: \.offset) { i, step in
                HStack(alignment: .top, spacing: 12) {
                    VStack {
                        Circle()
                            .fill(Color.blue)
                            .frame(width: 8, height: 8)
                        if i < path.steps.count - 1 {
                            Rectangle()
                                .fill(Color.blue.opacity(0.3))
                                .frame(width: 2)
                        }
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(step.role)
                            .font(.subheadline)
                            .fontWeight(.medium)
                        Text("\(step.organization) - \(String(format: "%.1f", step.timeframeYears))yr")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(step.estimatedComp.currencyFormatted)
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
            }

            Text(path.terminalOutcome)
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.top, 4)

            Text("Goal Alignment: \(path.alignmentWithGoals)")
                .font(.caption)
                .foregroundColor(.blue)
        }
        .cardStyle()
    }
}

struct DecisionPointCard: View {
    let point: DecisionPoint

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "arrow.triangle.branch")
                    .foregroundColor(.orange)
                Text("At ~\(String(format: "%.1f", point.timeframeYears)) years")
                    .font(.subheadline)
                    .fontWeight(.medium)
            }

            Text(point.decision)
                .font(.subheadline)

            ForEach(point.options, id: \.self) { option in
                Label(option, systemImage: "circle")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Text("Recommended: \(point.recommendation)")
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.blue)
        }
        .cardStyle()
    }
}

struct StressTestCard: View {
    let result: StressTestResultResponse

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(result.assumption)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Spacer()
                Text(result.impact)
                    .font(.caption)
                    .fontWeight(.bold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.forStressImpact(result.impact).opacity(0.15))
                    .foregroundColor(Color.forStressImpact(result.impact))
                    .cornerRadius(6)
            }

            HStack {
                VStack(alignment: .leading) {
                    Text("Assumed")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(result.originalValue)
                        .font(.caption)
                }
                Image(systemName: "arrow.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
                VStack(alignment: .leading) {
                    Text("Stressed")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(result.stressedValue)
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }

            Text(result.explanation)
                .font(.caption)
                .foregroundColor(.secondary)

            HStack {
                Image(systemName: "shield")
                    .foregroundColor(.green)
                Text(result.mitigationStrategy)
                    .font(.caption)
                    .foregroundColor(.green)
            }
        }
        .cardStyle()
    }
}

struct EmptyAnalysisCard: View {
    let title: String
    let description: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "brain")
                .font(.largeTitle)
                .foregroundColor(.secondary)
            Text(title)
                .font(.headline)
            Text(description)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(32)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}
