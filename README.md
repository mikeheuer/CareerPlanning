# Career Advisor - AI-Powered Career Intelligence for iOS

An iOS application that leverages Claude AI (Opus 4.6) to provide two core capabilities:

1. **Relationship Graph Intelligence** - AI agents that map connection networks, identify non-obvious introduction paths, monitor trigger events, and surface connection recommendations with timing rationale.

2. **Synthetic Scenario Planning** - AI-assisted decision analysis for career moves including compensation analysis, career trajectory probability trees, org dynamics assessment, market trends, and assumption stress testing.

## Architecture

```
CareerAdvisor/
├── App/
│   └── CareerAdvisorApp.swift              # App entry point
├── Models/
│   └── DataModels.swift                    # All data models
├── Services/
│   ├── ClaudeAPIService.swift              # Raw HTTP → Claude API
│   ├── PersistenceService.swift            # JSON file persistence
│   ├── RelationshipGraphEngine.swift       # Relationship intelligence
│   └── ScenarioPlanningEngine.swift        # Scenario planning engine
├── ViewModels/
│   ├── AppState.swift                      # Central state manager
│   ├── NetworkViewModel.swift              # Network tab VM
│   └── ScenarioViewModel.swift             # Scenario analysis VM
├── Views/
│   ├── MainTabView.swift                   # Tab bar + onboarding
│   ├── Dashboard/
│   │   └── DashboardView.swift             # Home dashboard
│   ├── Goals/
│   │   ├── GoalsView.swift                 # Goals list
│   │   └── GoalDetailView.swift            # Goal detail + editor
│   ├── Network/
│   │   ├── NetworkView.swift               # Network intelligence hub
│   │   └── ContactDetailView.swift         # Contact detail + editor
│   ├── Scenarios/
│   │   ├── ScenariosView.swift             # Scenarios list
│   │   ├── ScenarioBuilderView.swift       # Create new scenario
│   │   └── ScenarioDetailView.swift        # Full scenario analysis
│   └── Settings/
│       └── SettingsView.swift              # Profile + settings
└── Utilities/
    └── Extensions.swift                    # Shared extensions
```

## Requirements

- iOS 17.0+
- Xcode 15.0+
- Anthropic API Key (Claude Opus 4.6)

## Setup

### 1. Create Xcode Project

1. Open Xcode → File → New → Project
2. Choose **App** under iOS
3. Product Name: `CareerAdvisor`
4. Interface: **SwiftUI**
5. Language: **Swift**
6. Save to the repository root

### 2. Add Source Files

1. Delete the auto-generated `ContentView.swift`
2. Drag the `CareerAdvisor/` folder contents into the Xcode project navigator
3. Ensure all `.swift` files are added to the target

### 3. Configure the Project

- Set deployment target to **iOS 17.0**
- No external dependencies required — the app uses only Foundation and SwiftUI

### 4. Run

1. Build and run on simulator or device
2. Enter your Anthropic API key on first launch
3. Set up your profile in Settings

## Features

### Relationship Graph Intelligence

- **Network Analysis**: AI analyzes your entire contact network, identifies clusters, gaps, and priority actions
- **Introduction Path Finding**: Discovers non-obvious paths to reach target people or organizations through your existing network
- **Trigger Event Detection**: Monitors for events (funding rounds, job changes, conferences, promotions) that create networking opportunities
- **Connection Recommendations**: "You should connect X and Y because Z" with timing rationale based on your goals

### Synthetic Scenario Planning

- **Full Scenario Analysis**: Comprehensive evaluation of a career move including compensation, trajectory, org dynamics, and market trends
- **Compensation Deep Dive**: Current vs. offered package comparison with market benchmarks, equity risk analysis, and year-by-year projections
- **Career Trajectory Trees**: Probability-weighted paths showing where a role could lead over 5 years with decision points
- **Stress Testing**: Identifies and tests key assumptions, showing impact and mitigation strategies
- **Interactive Follow-up**: Ask the AI follow-up questions about any analysis

### Additional Features

- **Goal Tracking**: Set and track career goals with milestones
- **Contact Management**: Maintain your professional network with relationship strength tracking and interaction logging
- **Organization Tracking**: Track companies of interest with recent events
- **Local Persistence**: All data stored locally on device as JSON
- **API Key Security**: Key stored locally, sent directly to Anthropic API only

## Technical Details

### Claude API Integration

The app communicates directly with the Claude API via raw HTTP (URLSession) since there is no official Swift SDK. Key design choices:

- **Model**: Claude Opus 4.6 (`claude-opus-4-6`)
- **Adaptive Thinking**: Enabled by default for complex analysis
- **Structured Output**: System prompts instruct JSON-only responses; the app parses responses into typed Swift models
- **Actor-based service**: `ClaudeAPIService` is an actor for thread-safe API access

### Data Flow

```
User Input → ViewModel → Engine (builds prompt) → ClaudeAPIService → Claude API
                                                                         ↓
User sees ← ViewModel ← Engine (parses response) ← JSON Response ←──────┘
```

### Persistence

Data is persisted as JSON files in the app's Documents directory:
- `career_advisor_data.json` — All user data (profile, contacts, goals, scenarios, etc.)
- `career_advisor_settings.json` — App settings and API key
