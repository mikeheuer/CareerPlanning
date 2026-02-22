import Foundation

// MARK: - Relationship Graph Intelligence Engine

/// Uses Claude to analyze connection networks, identify introduction paths,
/// monitor trigger events, and generate connection recommendations.
class RelationshipGraphEngine {
    private let apiService: ClaudeAPIService

    init(apiService: ClaudeAPIService) {
        self.apiService = apiService
    }

    // MARK: - Network Analysis

    /// Analyzes the user's entire connection network and generates insights.
    func analyzeNetwork(
        contacts: [Contact],
        goals: [Goal],
        userProfile: UserProfile
    ) async throws -> NetworkAnalysis {
        let contactSummaries = contacts.map { contact in
            """
            - \(contact.name) | \(contact.title) @ \(contact.organization) | \
            Strength: \(contact.relationshipStrength)/10 | \
            Type: \(contact.connectionType.rawValue) | \
            Tags: \(contact.tags.joined(separator: ", ")) | \
            Last interaction: \(contact.lastInteractionDate?.formatted() ?? "Never")\
            \(contact.connectedThrough.map { " | Via: \($0)" } ?? "")
            """
        }.joined(separator: "\n")

        let goalSummaries = goals.filter { $0.status == .active }.map { goal in
            "- \(goal.title) (\(goal.type.rawValue), \(goal.priority.rawValue) priority): \(goal.description)"
        }.joined(separator: "\n")

        let systemPrompt = """
        You are an expert career network analyst and relationship intelligence agent. \
        Your job is to analyze professional networks, identify strategic connections, \
        find non-obvious introduction paths, and recommend high-value networking actions.

        Always consider timing, mutual benefit, and the user's specific career goals.
        """

        let userMessage = """
        Analyze this professional network for \(userProfile.name) (\(userProfile.currentTitle) at \(userProfile.currentOrganization)):

        CAREER GOALS:
        \(goalSummaries.isEmpty ? "No goals set yet" : goalSummaries)

        CONNECTIONS (\(contacts.count) total):
        \(contactSummaries.isEmpty ? "No contacts added yet" : contactSummaries)

        Provide your analysis as JSON with this exact structure:
        {
            "networkStrengthScore": <0-100>,
            "keyInsights": ["insight1", "insight2", ...],
            "gapAreas": ["gap1", "gap2", ...],
            "clusterAnalysis": [
                {
                    "clusterName": "name",
                    "members": ["name1", "name2"],
                    "strength": "strong/moderate/weak"
                }
            ],
            "priorityActions": [
                {
                    "action": "description",
                    "reason": "why",
                    "urgency": "high/medium/low"
                }
            ]
        }
        """

        return try await apiService.chatAndParse(
            systemPrompt: systemPrompt,
            userMessage: userMessage,
            as: NetworkAnalysis.self
        )
    }

    // MARK: - Introduction Path Finding

    /// Identifies non-obvious introduction paths between the user and a target person/org.
    func findIntroductionPaths(
        target: String,
        contacts: [Contact],
        userProfile: UserProfile
    ) async throws -> [IntroductionPath] {
        let contactSummaries = contacts.map { contact in
            "\(contact.name) | \(contact.title) @ \(contact.organization) | Strength: \(contact.relationshipStrength)/10 | Via: \(contact.connectedThrough ?? "direct")"
        }.joined(separator: "\n")

        let systemPrompt = """
        You are a networking strategist specializing in finding introduction paths. \
        Given a target person or organization, analyze the user's existing network to find \
        the best paths for a warm introduction. Consider relationship strength, recency of \
        interaction, and mutual relevance.
        """

        let userMessage = """
        Find introduction paths to: \(target)

        User: \(userProfile.name), \(userProfile.currentTitle) at \(userProfile.currentOrganization)

        Existing network:
        \(contactSummaries)

        Respond with JSON:
        {
            "paths": [
                {
                    "steps": ["Person A introduces to Person B", "Person B introduces to Target"],
                    "likelihood": <0.0-1.0>,
                    "rationale": "why this path works",
                    "suggestedApproach": "how to initiate"
                }
            ]
        }
        """

        let result = try await apiService.chatAndParse(
            systemPrompt: systemPrompt,
            userMessage: userMessage,
            as: IntroductionPathResponse.self
        )

        return result.paths
    }

    // MARK: - Trigger Event Analysis

    /// Analyzes recent events and identifies actionable trigger events.
    func analyzeTriggerEvents(
        contacts: [Contact],
        organizations: [Organization],
        goals: [Goal],
        userProfile: UserProfile,
        recentContext: String = ""
    ) async throws -> [TriggerEventSuggestion] {
        let orgEvents = organizations.flatMap { org in
            org.recentEvents.map { event in
                "\(org.name): \(event.title) (\(event.type.rawValue)) - \(event.date.formatted())"
            }
        }.joined(separator: "\n")

        let systemPrompt = """
        You are a career intelligence agent that monitors professional events and identifies \
        actionable trigger moments. A trigger event is something that creates a natural reason \
        to reach out, reconnect, or make an introduction.

        Examples: funding rounds create hiring needs, job changes create reconnection opportunities, \
        conference attendance creates face-to-face meeting chances, promotions create congratulation touchpoints.
        """

        let userMessage = """
        Identify trigger events and opportunities for \(userProfile.name) (\(userProfile.currentTitle)):

        GOALS:
        \(goals.filter { $0.status == .active }.map { "- \($0.title): \($0.description)" }.joined(separator: "\n"))

        KNOWN ORGANIZATION EVENTS:
        \(orgEvents.isEmpty ? "None recorded" : orgEvents)

        ADDITIONAL CONTEXT:
        \(recentContext.isEmpty ? "None" : recentContext)

        NETWORK CONTACTS:
        \(contacts.prefix(20).map { "- \($0.name) @ \($0.organization)" }.joined(separator: "\n"))

        Respond with JSON:
        {
            "triggerEvents": [
                {
                    "title": "event title",
                    "type": "Funding Round|Job Change|Conference|Promotion|Company News|Industry Shift|New Role Posted|Other",
                    "description": "what happened",
                    "suggestedAction": "what the user should do",
                    "relevantContacts": ["contact name"],
                    "timingRationale": "why now is the right time",
                    "priority": "Critical|High|Medium|Low",
                    "actionWindowDays": 14
                }
            ]
        }
        """

        let result = try await apiService.chatAndParse(
            systemPrompt: systemPrompt,
            userMessage: userMessage,
            as: TriggerEventResponse.self
        )

        return result.triggerEvents
    }

    // MARK: - Connection Recommendations

    /// Generates "you should connect X and Y because Z" recommendations with timing rationale.
    func generateConnectionRecommendations(
        contacts: [Contact],
        goals: [Goal],
        triggerEvents: [TriggerEvent],
        userProfile: UserProfile
    ) async throws -> [ConnectionRecommendationSuggestion] {
        let contactDetails = contacts.map { contact in
            """
            \(contact.name) | \(contact.title) @ \(contact.organization) | \
            Strength: \(contact.relationshipStrength)/10 | Tags: \(contact.tags.joined(separator: ", ")) | \
            Connection: \(contact.connectionType.rawValue)
            """
        }.joined(separator: "\n")

        let activeGoals = goals.filter { $0.status == .active }.map { goal in
            "\(goal.title) (\(goal.type.rawValue)): \(goal.description)"
        }.joined(separator: "\n")

        let recentTriggers = triggerEvents.prefix(10).map { event in
            "\(event.title) (\(event.type.rawValue)): \(event.description)"
        }.joined(separator: "\n")

        let systemPrompt = """
        You are a strategic networking advisor. Your role is to identify which people in the user's \
        network should be connected to each other, or which new connections the user should pursue, \
        based on mutual benefit, career goals, and current timing.

        Every recommendation must include:
        1. WHO should be connected
        2. WHY (the strategic rationale)
        3. WHEN (timing rationale - why now specifically)
        4. HOW (the introduction path)
        """

        let userMessage = """
        Generate connection recommendations for \(userProfile.name) (\(userProfile.currentTitle) at \(userProfile.currentOrganization)):

        ACTIVE GOALS:
        \(activeGoals.isEmpty ? "None" : activeGoals)

        NETWORK (\(contacts.count) contacts):
        \(contactDetails.isEmpty ? "No contacts" : contactDetails)

        RECENT TRIGGER EVENTS:
        \(recentTriggers.isEmpty ? "None" : recentTriggers)

        Respond with JSON:
        {
            "recommendations": [
                {
                    "recommendedContactName": "who to connect with",
                    "targetContactName": "the target person (could be existing contact or new)",
                    "reason": "strategic rationale for this connection",
                    "timingRationale": "why now is the optimal time",
                    "introductionPath": ["Step 1", "Step 2"],
                    "priorityScore": <0-100>,
                    "relatedGoals": ["goal title"]
                }
            ]
        }
        """

        let result = try await apiService.chatAndParse(
            systemPrompt: systemPrompt,
            userMessage: userMessage,
            as: ConnectionRecommendationResponse.self
        )

        return result.recommendations
    }
}

// MARK: - Response Types

struct NetworkAnalysis: Codable {
    let networkStrengthScore: Int
    let keyInsights: [String]
    let gapAreas: [String]
    let clusterAnalysis: [NetworkCluster]
    let priorityActions: [PriorityAction]
}

struct NetworkCluster: Codable {
    let clusterName: String
    let members: [String]
    let strength: String
}

struct PriorityAction: Codable {
    let action: String
    let reason: String
    let urgency: String
}

struct IntroductionPath: Codable {
    let steps: [String]
    let likelihood: Double
    let rationale: String
    let suggestedApproach: String
}

struct IntroductionPathResponse: Codable {
    let paths: [IntroductionPath]
}

struct TriggerEventSuggestion: Codable {
    let title: String
    let type: String
    let description: String
    let suggestedAction: String
    let relevantContacts: [String]
    let timingRationale: String
    let priority: String
    let actionWindowDays: Int
}

struct TriggerEventResponse: Codable {
    let triggerEvents: [TriggerEventSuggestion]
}

struct ConnectionRecommendationSuggestion: Codable {
    let recommendedContactName: String
    let targetContactName: String
    let reason: String
    let timingRationale: String
    let introductionPath: [String]
    let priorityScore: Double
    let relatedGoals: [String]
}

struct ConnectionRecommendationResponse: Codable {
    let recommendations: [ConnectionRecommendationSuggestion]
}
