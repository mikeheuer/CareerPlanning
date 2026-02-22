import Foundation

// MARK: - Synthetic Scenario Planning Engine

/// Uses Claude to help users think through career decisions with compensation analysis,
/// career trajectory probability trees, org dynamics, market trends, and stress testing.
class ScenarioPlanningEngine {
    private let apiService: ClaudeAPIService

    init(apiService: ClaudeAPIService) {
        self.apiService = apiService
    }

    // MARK: - Full Scenario Analysis

    /// Runs a complete scenario analysis for a potential career move.
    func analyzeScenario(
        scenario: Scenario,
        userProfile: UserProfile,
        goals: [Goal]
    ) async throws -> ScenarioAnalysisResult {
        let systemPrompt = """
        You are an expert career strategist and compensation analyst. You help professionals \
        evaluate career transitions by analyzing compensation (current vs. future, including \
        equity and total comp), building career trajectory probability trees, assessing \
        organizational dynamics, evaluating market trends, and stress-testing assumptions.

        Be rigorous, data-informed, and honest. Don't sugarcoat risks. Provide actionable \
        insights that help the user make a well-informed decision.
        """

        let userMessage = """
        Perform a comprehensive scenario analysis for this career move:

        CURRENT SITUATION:
        - Name: \(userProfile.name)
        - Current Role: \(userProfile.currentTitle) at \(userProfile.currentOrganization)
        - Experience: \(userProfile.yearsOfExperience) years
        - Industry: \(userProfile.industry)
        - Skills: \(userProfile.skills.joined(separator: ", "))
        - Current Comp: Base $\(Int(scenario.currentCompensation.baseSalary)), \
        Bonus $\(Int(scenario.currentCompensation.bonus)), \
        Equity $\(Int(scenario.currentCompensation.equity)) over \(scenario.currentCompensation.equityVestingYears) years

        TARGET OPPORTUNITY:
        - Organization: \(scenario.targetOrganization)
        - Role: \(scenario.targetRole)
        - Offered Comp: Base $\(Int(scenario.offeredCompensation.baseSalary)), \
        Bonus $\(Int(scenario.offeredCompensation.bonus)), \
        Equity $\(Int(scenario.offeredCompensation.equity)) over \(scenario.offeredCompensation.equityVestingYears) years

        CAREER GOALS:
        \(goals.filter { $0.status == .active }.map { "- \($0.title): \($0.description)" }.joined(separator: "\n"))

        Provide a comprehensive analysis as JSON:
        {
            "compensationAnalysis": {
                "currentTotalComp": <annual total>,
                "offeredTotalComp": <annual total>,
                "marketMedian": <estimated market median for this role>,
                "marketP75": <75th percentile>,
                "marketP90": <90th percentile>,
                "yearOneComparison": <% difference year 1>,
                "yearThreeProjection": <projected total comp at year 3>,
                "yearFiveProjection": <projected total comp at year 5>,
                "riskAdjustedValue": <equity risk-adjusted value>,
                "insights": ["insight1", "insight2"]
            },
            "trajectoryTree": {
                "nodes": [
                    {
                        "title": "node title",
                        "role": "role title",
                        "timeframeYears": 0,
                        "probability": 0.0,
                        "compensationEstimate": 0,
                        "description": "description",
                        "isRoot": true,
                        "children": [
                            {
                                "title": "child node",
                                "role": "next role",
                                "timeframeYears": 2,
                                "probability": 0.6,
                                "compensationEstimate": 0,
                                "description": "description",
                                "isRoot": false,
                                "children": [],
                                "factors": ["factor1"]
                            }
                        ],
                        "factors": []
                    }
                ]
            },
            "orgDynamicsAnalysis": "detailed analysis of the target org's dynamics...",
            "marketTrendsAnalysis": "analysis of relevant market trends...",
            "overallRecommendation": "comprehensive recommendation...",
            "confidenceScore": <0-100>,
            "keyRisks": ["risk1", "risk2"],
            "keyOpportunities": ["opportunity1", "opportunity2"]
        }
        """

        return try await apiService.chatAndParse(
            systemPrompt: systemPrompt,
            userMessage: userMessage,
            as: ScenarioAnalysisResult.self
        )
    }

    // MARK: - Compensation Deep Dive

    /// Performs a detailed compensation analysis comparing current and offered packages.
    func analyzeCompensation(
        current: Compensation,
        offered: Compensation,
        role: String,
        organization: String,
        industry: String,
        yearsExperience: Int
    ) async throws -> DetailedCompensationAnalysis {
        let systemPrompt = """
        You are a compensation expert with deep knowledge of tech and industry salary data. \
        Analyze compensation packages holistically, including base, bonus, equity (with risk adjustment), \
        benefits, and long-term trajectory. Consider vesting schedules, equity risk profiles \
        (startup vs. public company), and market benchmarks.
        """

        let userMessage = """
        Compare these compensation packages for a \(role) with \(yearsExperience) years experience in \(industry):

        CURRENT PACKAGE:
        - Base: $\(Int(current.baseSalary))
        - Bonus: $\(Int(current.bonus))
        - Equity: $\(Int(current.equity)) over \(current.equityVestingYears) years
        - Other: \(current.otherBenefits.isEmpty ? "Standard" : current.otherBenefits)

        OFFERED PACKAGE (\(organization)):
        - Base: $\(Int(offered.baseSalary))
        - Bonus: $\(Int(offered.bonus))
        - Equity: $\(Int(offered.equity)) over \(offered.equityVestingYears) years
        - Other: \(offered.otherBenefits.isEmpty ? "Standard" : offered.otherBenefits)

        Respond with JSON:
        {
            "summary": "executive summary",
            "currentAnnualTotal": <number>,
            "offeredAnnualTotal": <number>,
            "yearByYearComparison": [
                {"year": 1, "currentTotal": 0, "offeredTotal": 0, "difference": 0}
            ],
            "equityAnalysis": {
                "currentEquityAnnual": 0,
                "offeredEquityAnnual": 0,
                "riskFactor": "low/medium/high",
                "riskAdjustedOfferedEquity": 0,
                "explanation": "details"
            },
            "marketPosition": {
                "percentile": 0,
                "medianForRole": 0,
                "assessment": "above/at/below market"
            },
            "negotiationInsights": ["insight1", "insight2"],
            "hiddenCosts": ["cost1", "cost2"],
            "recommendation": "overall recommendation"
        }
        """

        return try await apiService.chatAndParse(
            systemPrompt: systemPrompt,
            userMessage: userMessage,
            as: DetailedCompensationAnalysis.self
        )
    }

    // MARK: - Stress Testing

    /// Stress tests the assumptions in a scenario.
    func stressTestScenario(
        scenario: Scenario,
        userProfile: UserProfile,
        customAssumptions: [String] = []
    ) async throws -> [StressTestResultResponse] {
        let systemPrompt = """
        You are a risk analyst specializing in career transitions. Your job is to identify \
        the key assumptions underlying a career decision, then stress test each one by \
        considering what happens if the assumption is wrong.

        For each assumption, provide:
        1. The assumption being tested
        2. The original/optimistic value
        3. The stressed/pessimistic value
        4. The impact level (minimal/moderate/significant/severe)
        5. A clear explanation of consequences
        6. A mitigation strategy
        """

        let userMessage = """
        Stress test this career scenario:

        Moving from \(userProfile.currentTitle) at \(userProfile.currentOrganization) \
        to \(scenario.targetRole) at \(scenario.targetOrganization).

        Current comp: $\(Int(scenario.currentCompensation.totalAnnual))/year total
        Offered comp: $\(Int(scenario.offeredCompensation.totalAnnual))/year total

        \(customAssumptions.isEmpty ? "" : "SPECIFIC ASSUMPTIONS TO TEST:\n\(customAssumptions.map { "- \($0)" }.joined(separator: "\n"))")

        Respond with JSON:
        {
            "stressTests": [
                {
                    "assumption": "what is being assumed",
                    "originalValue": "the optimistic assumption",
                    "stressedValue": "what if this goes wrong",
                    "impact": "Minimal|Moderate|Significant|Severe",
                    "explanation": "detailed consequences",
                    "mitigationStrategy": "how to protect against this"
                }
            ]
        }
        """

        let result = try await apiService.chatAndParse(
            systemPrompt: systemPrompt,
            userMessage: userMessage,
            as: StressTestResponse.self
        )

        return result.stressTests
    }

    // MARK: - Career Trajectory Analysis

    /// Builds a probability tree of career trajectories from a given starting point.
    func buildTrajectoryTree(
        startingRole: String,
        organization: String,
        industry: String,
        yearsExperience: Int,
        skills: [String],
        goals: [Goal]
    ) async throws -> TrajectoryTreeResponse {
        let systemPrompt = """
        You are a career trajectory analyst. Build realistic probability trees for career \
        progression. Consider industry norms, organizational structure, skill development, \
        market dynamics, and the individual's goals.

        Each path should have honest probability estimates. Not everyone becomes a CEO - \
        be realistic about progression rates and alternative paths.
        """

        let userMessage = """
        Build a 5-year career trajectory tree:

        Starting point: \(startingRole) at \(organization)
        Industry: \(industry)
        Experience: \(yearsExperience) years
        Key skills: \(skills.joined(separator: ", "))
        Goals: \(goals.map { $0.title }.joined(separator: ", "))

        Respond with JSON:
        {
            "trajectories": [
                {
                    "pathName": "Most Likely Path",
                    "probability": 0.45,
                    "steps": [
                        {
                            "role": "role title",
                            "organization": "org or type",
                            "timeframeYears": 2,
                            "estimatedComp": 200000,
                            "keyRequirements": ["req1", "req2"],
                            "risks": ["risk1"]
                        }
                    ],
                    "terminalOutcome": "where this path leads in 5 years",
                    "alignmentWithGoals": "how well this aligns with stated goals"
                }
            ],
            "criticalDecisionPoints": [
                {
                    "timeframeYears": 1.5,
                    "decision": "what decision needs to be made",
                    "options": ["option1", "option2"],
                    "recommendation": "suggested approach"
                }
            ]
        }
        """

        return try await apiService.chatAndParse(
            systemPrompt: systemPrompt,
            userMessage: userMessage,
            as: TrajectoryTreeResponse.self
        )
    }

    // MARK: - Interactive Follow-up

    /// Allows the user to ask follow-up questions about a scenario analysis.
    func askFollowUp(
        scenario: Scenario,
        previousAnalysis: String,
        question: String,
        userProfile: UserProfile
    ) async throws -> String {
        let systemPrompt = """
        You are a career strategist helping evaluate a career transition. You've already \
        provided an initial analysis and the user has a follow-up question. Answer thoroughly \
        and honestly, referencing the previous analysis where relevant.
        """

        let messages: [[String: Any]] = [
            [
                "role": "user",
                "content": """
                I'm considering moving from \(userProfile.currentTitle) at \(userProfile.currentOrganization) \
                to \(scenario.targetRole) at \(scenario.targetOrganization).
                """
            ],
            [
                "role": "assistant",
                "content": previousAnalysis
            ],
            [
                "role": "user",
                "content": question
            ]
        ]

        return try await apiService.chatWithHistory(
            systemPrompt: systemPrompt,
            conversationHistory: messages
        )
    }
}

// MARK: - Response Types

struct ScenarioAnalysisResult: Codable {
    let compensationAnalysis: CompensationAnalysis
    let trajectoryTree: TrajectoryTreeJSON
    let orgDynamicsAnalysis: String
    let marketTrendsAnalysis: String
    let overallRecommendation: String
    let confidenceScore: Double
    let keyRisks: [String]
    let keyOpportunities: [String]
}

struct TrajectoryTreeJSON: Codable {
    let nodes: [TrajectoryNodeJSON]
}

struct TrajectoryNodeJSON: Codable {
    let title: String
    let role: String
    let timeframeYears: Double
    let probability: Double
    let compensationEstimate: Double
    let description: String
    let isRoot: Bool?
    let children: [TrajectoryNodeJSON]?
    let factors: [String]?
}

struct DetailedCompensationAnalysis: Codable {
    let summary: String
    let currentAnnualTotal: Double
    let offeredAnnualTotal: Double
    let yearByYearComparison: [YearComparison]
    let equityAnalysis: EquityAnalysis
    let marketPosition: MarketPosition
    let negotiationInsights: [String]
    let hiddenCosts: [String]
    let recommendation: String
}

struct YearComparison: Codable {
    let year: Int
    let currentTotal: Double
    let offeredTotal: Double
    let difference: Double
}

struct EquityAnalysis: Codable {
    let currentEquityAnnual: Double
    let offeredEquityAnnual: Double
    let riskFactor: String
    let riskAdjustedOfferedEquity: Double
    let explanation: String
}

struct MarketPosition: Codable {
    let percentile: Int
    let medianForRole: Double
    let assessment: String
}

struct StressTestResultResponse: Codable {
    let assumption: String
    let originalValue: String
    let stressedValue: String
    let impact: String
    let explanation: String
    let mitigationStrategy: String
}

struct StressTestResponse: Codable {
    let stressTests: [StressTestResultResponse]
}

struct TrajectoryTreeResponse: Codable {
    let trajectories: [TrajectoryPath]
    let criticalDecisionPoints: [DecisionPoint]
}

struct TrajectoryPath: Codable {
    let pathName: String
    let probability: Double
    let steps: [TrajectoryStep]
    let terminalOutcome: String
    let alignmentWithGoals: String
}

struct TrajectoryStep: Codable {
    let role: String
    let organization: String
    let timeframeYears: Double
    let estimatedComp: Double
    let keyRequirements: [String]
    let risks: [String]
}

struct DecisionPoint: Codable {
    let timeframeYears: Double
    let decision: String
    let options: [String]
    let recommendation: String
}
