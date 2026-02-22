import Foundation

// MARK: - User Profile

struct UserProfile: Codable, Identifiable {
    let id: UUID
    var name: String
    var currentTitle: String
    var currentOrganization: String
    var currentCompensation: Compensation
    var skills: [String]
    var interests: [String]
    var yearsOfExperience: Int
    var industry: String
    var bio: String

    init(
        id: UUID = UUID(),
        name: String = "",
        currentTitle: String = "",
        currentOrganization: String = "",
        currentCompensation: Compensation = Compensation(),
        skills: [String] = [],
        interests: [String] = [],
        yearsOfExperience: Int = 0,
        industry: String = "",
        bio: String = ""
    ) {
        self.id = id
        self.name = name
        self.currentTitle = currentTitle
        self.currentOrganization = currentOrganization
        self.currentCompensation = currentCompensation
        self.skills = skills
        self.interests = interests
        self.yearsOfExperience = yearsOfExperience
        self.industry = industry
        self.bio = bio
    }
}

// MARK: - Compensation

struct Compensation: Codable {
    var baseSalary: Double
    var bonus: Double
    var equity: Double
    var equityVestingYears: Int
    var otherBenefits: String
    var currency: String

    var totalAnnual: Double {
        baseSalary + bonus + (equity / Double(max(equityVestingYears, 1)))
    }

    init(
        baseSalary: Double = 0,
        bonus: Double = 0,
        equity: Double = 0,
        equityVestingYears: Int = 4,
        otherBenefits: String = "",
        currency: String = "USD"
    ) {
        self.baseSalary = baseSalary
        self.bonus = bonus
        self.equity = equity
        self.equityVestingYears = equityVestingYears
        self.otherBenefits = otherBenefits
        self.currency = currency
    }
}

// MARK: - Goal

struct Goal: Codable, Identifiable {
    let id: UUID
    var title: String
    var description: String
    var type: GoalType
    var targetDate: Date?
    var priority: Priority
    var status: GoalStatus
    var milestones: [Milestone]
    var createdAt: Date

    init(
        id: UUID = UUID(),
        title: String = "",
        description: String = "",
        type: GoalType = .role,
        targetDate: Date? = nil,
        priority: Priority = .medium,
        status: GoalStatus = .active,
        milestones: [Milestone] = [],
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.type = type
        self.targetDate = targetDate
        self.priority = priority
        self.status = status
        self.milestones = milestones
        self.createdAt = createdAt
    }
}

enum GoalType: String, Codable, CaseIterable {
    case role = "Target Role"
    case organization = "Target Organization"
    case skill = "Skill Development"
    case network = "Network Expansion"
    case compensation = "Compensation Target"
    case leadership = "Leadership Growth"
}

enum Priority: String, Codable, CaseIterable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    case critical = "Critical"
}

enum GoalStatus: String, Codable, CaseIterable {
    case active = "Active"
    case paused = "Paused"
    case completed = "Completed"
    case abandoned = "Abandoned"
}

struct Milestone: Codable, Identifiable {
    let id: UUID
    var title: String
    var isCompleted: Bool
    var completedAt: Date?

    init(id: UUID = UUID(), title: String = "", isCompleted: Bool = false, completedAt: Date? = nil) {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
        self.completedAt = completedAt
    }
}

// MARK: - Contact

struct Contact: Codable, Identifiable {
    let id: UUID
    var name: String
    var title: String
    var organization: String
    var email: String
    var linkedInURL: String
    var relationshipStrength: Int // 1-10
    var connectionType: ConnectionType
    var connectedThrough: String? // Name of mutual connection
    var tags: [String]
    var notes: String
    var lastInteractionDate: Date?
    var interactions: [Interaction]
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String = "",
        title: String = "",
        organization: String = "",
        email: String = "",
        linkedInURL: String = "",
        relationshipStrength: Int = 5,
        connectionType: ConnectionType = .professional,
        connectedThrough: String? = nil,
        tags: [String] = [],
        notes: String = "",
        lastInteractionDate: Date? = nil,
        interactions: [Interaction] = [],
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.title = title
        self.organization = organization
        self.email = email
        self.linkedInURL = linkedInURL
        self.relationshipStrength = relationshipStrength
        self.connectionType = connectionType
        self.connectedThrough = connectedThrough
        self.tags = tags
        self.notes = notes
        self.lastInteractionDate = lastInteractionDate
        self.interactions = interactions
        self.createdAt = createdAt
    }
}

enum ConnectionType: String, Codable, CaseIterable {
    case direct = "Direct"
    case secondDegree = "2nd Degree"
    case thirdDegree = "3rd Degree"
    case professional = "Professional"
    case mentor = "Mentor"
    case mentee = "Mentee"
    case alumni = "Alumni"
    case conference = "Conference"
}

struct Interaction: Codable, Identifiable {
    let id: UUID
    var date: Date
    var type: InteractionType
    var notes: String

    init(id: UUID = UUID(), date: Date = Date(), type: InteractionType = .meeting, notes: String = "") {
        self.id = id
        self.date = date
        self.type = type
        self.notes = notes
    }
}

enum InteractionType: String, Codable, CaseIterable {
    case meeting = "Meeting"
    case email = "Email"
    case call = "Call"
    case coffee = "Coffee Chat"
    case conference = "Conference"
    case linkedin = "LinkedIn"
    case referral = "Referral"
    case introduction = "Introduction"
}

// MARK: - Organization

struct Organization: Codable, Identifiable {
    let id: UUID
    var name: String
    var industry: String
    var size: CompanySize
    var stage: CompanyStage
    var description: String
    var headquarters: String
    var recentEvents: [OrganizationEvent]
    var culture: String
    var growthTrajectory: String
    var contactIDs: [UUID]

    init(
        id: UUID = UUID(),
        name: String = "",
        industry: String = "",
        size: CompanySize = .mid,
        stage: CompanyStage = .growth,
        description: String = "",
        headquarters: String = "",
        recentEvents: [OrganizationEvent] = [],
        culture: String = "",
        growthTrajectory: String = "",
        contactIDs: [UUID] = []
    ) {
        self.id = id
        self.name = name
        self.industry = industry
        self.size = size
        self.stage = stage
        self.description = description
        self.headquarters = headquarters
        self.recentEvents = recentEvents
        self.culture = culture
        self.growthTrajectory = growthTrajectory
        self.contactIDs = contactIDs
    }
}

enum CompanySize: String, Codable, CaseIterable {
    case startup = "Startup (1-50)"
    case small = "Small (51-200)"
    case mid = "Mid (201-1000)"
    case large = "Large (1001-5000)"
    case enterprise = "Enterprise (5000+)"
}

enum CompanyStage: String, Codable, CaseIterable {
    case preSeed = "Pre-Seed"
    case seed = "Seed"
    case seriesA = "Series A"
    case seriesB = "Series B"
    case seriesC = "Series C+"
    case growth = "Growth"
    case publicCompany = "Public"
    case established = "Established"
}

struct OrganizationEvent: Codable, Identifiable {
    let id: UUID
    var type: OrgEventType
    var title: String
    var description: String
    var date: Date
    var source: String

    init(
        id: UUID = UUID(),
        type: OrgEventType = .other,
        title: String = "",
        description: String = "",
        date: Date = Date(),
        source: String = ""
    ) {
        self.id = id
        self.type = type
        self.title = title
        self.description = description
        self.date = date
        self.source = source
    }
}

enum OrgEventType: String, Codable, CaseIterable {
    case funding = "Funding Round"
    case acquisition = "Acquisition"
    case ipo = "IPO"
    case layoffs = "Layoffs"
    case expansion = "Expansion"
    case newProduct = "New Product"
    case leadershipChange = "Leadership Change"
    case partnership = "Partnership"
    case other = "Other"
}

// MARK: - Trigger Event

struct TriggerEvent: Codable, Identifiable {
    let id: UUID
    var type: TriggerEventType
    var title: String
    var description: String
    var relevantContactIDs: [UUID]
    var relevantGoalIDs: [UUID]
    var detectedDate: Date
    var actionWindow: DateInterval?
    var suggestedAction: String
    var priority: Priority
    var isActedUpon: Bool

    init(
        id: UUID = UUID(),
        type: TriggerEventType = .other,
        title: String = "",
        description: String = "",
        relevantContactIDs: [UUID] = [],
        relevantGoalIDs: [UUID] = [],
        detectedDate: Date = Date(),
        actionWindow: DateInterval? = nil,
        suggestedAction: String = "",
        priority: Priority = .medium,
        isActedUpon: Bool = false
    ) {
        self.id = id
        self.type = type
        self.title = title
        self.description = description
        self.relevantContactIDs = relevantContactIDs
        self.relevantGoalIDs = relevantGoalIDs
        self.detectedDate = detectedDate
        self.actionWindow = actionWindow
        self.suggestedAction = suggestedAction
        self.priority = priority
        self.isActedUpon = isActedUpon
    }
}

enum TriggerEventType: String, Codable, CaseIterable {
    case fundingRound = "Funding Round"
    case jobChange = "Job Change"
    case conferenceAttendance = "Conference"
    case promotion = "Promotion"
    case companyNews = "Company News"
    case industryShift = "Industry Shift"
    case publicSpeaking = "Public Speaking"
    case publication = "Publication"
    case newRole = "New Role Posted"
    case other = "Other"
}

// MARK: - Connection Recommendation

struct ConnectionRecommendation: Codable, Identifiable {
    let id: UUID
    var recommendedContactID: UUID?
    var recommendedContactName: String
    var targetContactName: String
    var reason: String
    var timingRationale: String
    var introductionPath: [String] // Names forming the path
    var relatedGoalIDs: [UUID]
    var priorityScore: Double // 0-100
    var status: RecommendationStatus
    var createdAt: Date

    init(
        id: UUID = UUID(),
        recommendedContactID: UUID? = nil,
        recommendedContactName: String = "",
        targetContactName: String = "",
        reason: String = "",
        timingRationale: String = "",
        introductionPath: [String] = [],
        relatedGoalIDs: [UUID] = [],
        priorityScore: Double = 50,
        status: RecommendationStatus = .pending,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.recommendedContactID = recommendedContactID
        self.recommendedContactName = recommendedContactName
        self.targetContactName = targetContactName
        self.reason = reason
        self.timingRationale = timingRationale
        self.introductionPath = introductionPath
        self.relatedGoalIDs = relatedGoalIDs
        self.priorityScore = priorityScore
        self.status = status
        self.createdAt = createdAt
    }
}

enum RecommendationStatus: String, Codable, CaseIterable {
    case pending = "Pending"
    case accepted = "Accepted"
    case acted = "Acted Upon"
    case dismissed = "Dismissed"
    case expired = "Expired"
}

// MARK: - Scenario

struct Scenario: Codable, Identifiable {
    let id: UUID
    var title: String
    var targetOrganization: String
    var targetRole: String
    var currentCompensation: Compensation
    var offeredCompensation: Compensation
    var compensationAnalysis: CompensationAnalysis?
    var trajectoryTree: TrajectoryTree?
    var stressTestResults: [StressTestResult]
    var orgDynamicsAnalysis: String
    var marketTrendsAnalysis: String
    var overallRecommendation: String
    var confidenceScore: Double // 0-100
    var status: ScenarioStatus
    var createdAt: Date

    init(
        id: UUID = UUID(),
        title: String = "",
        targetOrganization: String = "",
        targetRole: String = "",
        currentCompensation: Compensation = Compensation(),
        offeredCompensation: Compensation = Compensation(),
        compensationAnalysis: CompensationAnalysis? = nil,
        trajectoryTree: TrajectoryTree? = nil,
        stressTestResults: [StressTestResult] = [],
        orgDynamicsAnalysis: String = "",
        marketTrendsAnalysis: String = "",
        overallRecommendation: String = "",
        confidenceScore: Double = 0,
        status: ScenarioStatus = .draft,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.targetOrganization = targetOrganization
        self.targetRole = targetRole
        self.currentCompensation = currentCompensation
        self.offeredCompensation = offeredCompensation
        self.compensationAnalysis = compensationAnalysis
        self.trajectoryTree = trajectoryTree
        self.stressTestResults = stressTestResults
        self.orgDynamicsAnalysis = orgDynamicsAnalysis
        self.marketTrendsAnalysis = marketTrendsAnalysis
        self.overallRecommendation = overallRecommendation
        self.confidenceScore = confidenceScore
        self.status = status
        self.createdAt = createdAt
    }
}

enum ScenarioStatus: String, Codable, CaseIterable {
    case draft = "Draft"
    case analyzing = "Analyzing"
    case complete = "Complete"
    case archived = "Archived"
}

struct CompensationAnalysis: Codable {
    var currentTotalComp: Double
    var offeredTotalComp: Double
    var marketMedian: Double
    var marketP75: Double
    var marketP90: Double
    var yearOneComparison: Double
    var yearThreeProjection: Double
    var yearFiveProjection: Double
    var riskAdjustedValue: Double
    var insights: [String]
}

struct TrajectoryTree: Codable {
    var nodes: [TrajectoryNode]
}

struct TrajectoryNode: Codable, Identifiable {
    let id: UUID
    var title: String
    var role: String
    var timeframeYears: Double
    var probability: Double // 0-1
    var compensationEstimate: Double
    var description: String
    var childNodeIDs: [UUID]
    var parentNodeID: UUID?
    var factors: [String]

    init(
        id: UUID = UUID(),
        title: String = "",
        role: String = "",
        timeframeYears: Double = 0,
        probability: Double = 0,
        compensationEstimate: Double = 0,
        description: String = "",
        childNodeIDs: [UUID] = [],
        parentNodeID: UUID? = nil,
        factors: [String] = []
    ) {
        self.id = id
        self.title = title
        self.role = role
        self.timeframeYears = timeframeYears
        self.probability = probability
        self.compensationEstimate = compensationEstimate
        self.description = description
        self.childNodeIDs = childNodeIDs
        self.parentNodeID = parentNodeID
        self.factors = factors
    }
}

struct StressTestResult: Codable, Identifiable {
    let id: UUID
    var assumption: String
    var originalValue: String
    var stressedValue: String
    var impact: StressImpact
    var explanation: String
    var mitigationStrategy: String

    init(
        id: UUID = UUID(),
        assumption: String = "",
        originalValue: String = "",
        stressedValue: String = "",
        impact: StressImpact = .moderate,
        explanation: String = "",
        mitigationStrategy: String = ""
    ) {
        self.id = id
        self.assumption = assumption
        self.originalValue = originalValue
        self.stressedValue = stressedValue
        self.impact = impact
        self.explanation = explanation
        self.mitigationStrategy = mitigationStrategy
    }
}

enum StressImpact: String, Codable, CaseIterable {
    case minimal = "Minimal"
    case moderate = "Moderate"
    case significant = "Significant"
    case severe = "Severe"
}

// MARK: - App Data Container

struct AppData: Codable {
    var userProfile: UserProfile
    var goals: [Goal]
    var contacts: [Contact]
    var organizations: [Organization]
    var triggerEvents: [TriggerEvent]
    var recommendations: [ConnectionRecommendation]
    var scenarios: [Scenario]

    init(
        userProfile: UserProfile = UserProfile(),
        goals: [Goal] = [],
        contacts: [Contact] = [],
        organizations: [Organization] = [],
        triggerEvents: [TriggerEvent] = [],
        recommendations: [ConnectionRecommendation] = [],
        scenarios: [Scenario] = []
    ) {
        self.userProfile = userProfile
        self.goals = goals
        self.contacts = contacts
        self.organizations = organizations
        self.triggerEvents = triggerEvents
        self.recommendations = recommendations
        self.scenarios = scenarios
    }
}
