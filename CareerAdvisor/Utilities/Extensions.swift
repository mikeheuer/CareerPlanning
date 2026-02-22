import Foundation
import SwiftUI

// MARK: - Date Extensions

extension Date {
    var relativeDescription: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter.localizedString(for: self, relativeTo: Date())
    }

    var shortFormatted: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: self)
    }
}

// MARK: - Number Formatting

extension Double {
    var currencyFormatted: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: self)) ?? "$\(Int(self))"
    }

    var percentFormatted: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .percent
        formatter.maximumFractionDigits = 1
        return formatter.string(from: NSNumber(value: self / 100)) ?? "\(Int(self))%"
    }
}

// MARK: - Color Extensions

extension Color {
    static let cardBackground = Color(.systemBackground)
    static let secondaryCardBackground = Color(.secondarySystemBackground)
    static let accentGreen = Color.green
    static let accentOrange = Color.orange
    static let accentRed = Color.red

    static func forPriority(_ priority: Priority) -> Color {
        switch priority {
        case .low: return .blue
        case .medium: return .orange
        case .high: return .red
        case .critical: return .purple
        }
    }

    static func forRelationshipStrength(_ strength: Int) -> Color {
        switch strength {
        case 1...3: return .red
        case 4...6: return .orange
        case 7...8: return .yellow
        case 9...10: return .green
        default: return .gray
        }
    }

    static func forStressImpact(_ impact: String) -> Color {
        switch impact.lowercased() {
        case "minimal": return .green
        case "moderate": return .yellow
        case "significant": return .orange
        case "severe": return .red
        default: return .gray
        }
    }

    static func forProbability(_ probability: Double) -> Color {
        switch probability {
        case 0..<0.25: return .red
        case 0.25..<0.5: return .orange
        case 0.5..<0.75: return .yellow
        case 0.75...1.0: return .green
        default: return .gray
        }
    }
}

// MARK: - View Extensions

extension View {
    func cardStyle() -> some View {
        self
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }

    func sectionHeaderStyle() -> some View {
        self
            .font(.headline)
            .foregroundColor(.primary)
    }
}

// MARK: - String Extensions

extension String {
    var initials: String {
        let parts = self.split(separator: " ")
        let firstInitial = parts.first?.prefix(1) ?? ""
        let lastInitial = parts.count > 1 ? parts.last?.prefix(1) ?? "" : ""
        return "\(firstInitial)\(lastInitial)".uppercased()
    }
}
