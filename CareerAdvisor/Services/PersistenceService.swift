import Foundation

// MARK: - Persistence Service

/// JSON file-based persistence for app data.
/// Stores data in the app's Documents directory.
class PersistenceService {
    static let shared = PersistenceService()

    private let fileManager = FileManager.default
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    private var documentsURL: URL {
        fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
    }

    private var dataFileURL: URL {
        documentsURL.appendingPathComponent("career_advisor_data.json")
    }

    private var settingsFileURL: URL {
        documentsURL.appendingPathComponent("career_advisor_settings.json")
    }

    private init() {
        encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601

        decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
    }

    // MARK: - App Data

    func loadAppData() -> AppData {
        guard fileManager.fileExists(atPath: dataFileURL.path) else {
            return AppData()
        }

        do {
            let data = try Data(contentsOf: dataFileURL)
            return try decoder.decode(AppData.self, from: data)
        } catch {
            print("Error loading app data: \(error)")
            return AppData()
        }
    }

    func saveAppData(_ appData: AppData) throws {
        let data = try encoder.encode(appData)
        try data.write(to: dataFileURL, options: .atomic)
    }

    // MARK: - Settings

    func loadSettings() -> AppSettings {
        guard fileManager.fileExists(atPath: settingsFileURL.path) else {
            return AppSettings()
        }

        do {
            let data = try Data(contentsOf: settingsFileURL)
            return try decoder.decode(AppSettings.self, from: data)
        } catch {
            print("Error loading settings: \(error)")
            return AppSettings()
        }
    }

    func saveSettings(_ settings: AppSettings) throws {
        let data = try encoder.encode(settings)
        try data.write(to: settingsFileURL, options: .atomic)
    }

    // MARK: - Export

    func exportData() throws -> Data {
        let appData = loadAppData()
        return try encoder.encode(appData)
    }

    func importData(from data: Data) throws {
        let appData = try decoder.decode(AppData.self, from: data)
        try saveAppData(appData)
    }
}

// MARK: - App Settings

struct AppSettings: Codable {
    var apiKey: String
    var enableNotifications: Bool
    var autoAnalyzeInterval: TimeInterval // in seconds
    var theme: AppTheme

    init(
        apiKey: String = "",
        enableNotifications: Bool = true,
        autoAnalyzeInterval: TimeInterval = 86400, // daily
        theme: AppTheme = .system
    ) {
        self.apiKey = apiKey
        self.enableNotifications = enableNotifications
        self.autoAnalyzeInterval = autoAnalyzeInterval
        self.theme = theme
    }
}

enum AppTheme: String, Codable, CaseIterable {
    case system = "System"
    case light = "Light"
    case dark = "Dark"
}
