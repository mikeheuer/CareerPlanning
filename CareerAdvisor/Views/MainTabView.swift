import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "chart.bar.fill")
                }

            GoalsView()
                .tabItem {
                    Label("Goals", systemImage: "target")
                }

            NetworkView()
                .tabItem {
                    Label("Network", systemImage: "person.3.fill")
                }

            ScenariosView()
                .tabItem {
                    Label("Scenarios", systemImage: "arrow.triangle.branch")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
        .overlay {
            if !appState.hasAPIKey {
                APIKeyOnboardingView()
            }
        }
    }
}

// MARK: - API Key Onboarding

struct APIKeyOnboardingView: View {
    @EnvironmentObject var appState: AppState
    @State private var apiKey = ""
    @State private var showingSetup = true

    var body: some View {
        if showingSetup {
            ZStack {
                Color.black.opacity(0.6)
                    .ignoresSafeArea()

                VStack(spacing: 24) {
                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 60))
                        .foregroundColor(.blue)

                    Text("Career Advisor")
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text("AI-powered career intelligence")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Enter your Anthropic API Key")
                            .font(.headline)

                        SecureField("sk-ant-...", text: $apiKey)
                            .textFieldStyle(.roundedBorder)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)

                        Text("Your key is stored locally on your device.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)

                    Button {
                        if !apiKey.isEmpty {
                            appState.updateAPIKey(apiKey)
                            showingSetup = false
                        }
                    } label: {
                        Text("Get Started")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(apiKey.isEmpty ? Color.gray : Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                    .disabled(apiKey.isEmpty)
                    .padding(.horizontal)
                }
                .padding(32)
                .background(Color(.systemBackground))
                .cornerRadius(20)
                .shadow(radius: 20)
                .padding(24)
            }
        }
    }
}
