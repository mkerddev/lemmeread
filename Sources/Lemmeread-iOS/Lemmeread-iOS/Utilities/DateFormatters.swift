import Foundation

/// Centralized date formatting utilities for consistent formatting across the app
struct DateFormatters {
    // MARK: - ISO 8601 Formatter (for API communication)

    nonisolated(unsafe) static let iso8601: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    // MARK: - Display Formatters

    /// Format for displaying date and time (e.g., "Dec 9, 2025, 2:30 PM")
    static let dateTime: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()

    /// Format for displaying date only (e.g., "Dec 9, 2025")
    static let dateOnly: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()

    /// Format for displaying time only (e.g., "2:30 PM")
    static let timeOnly: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter
    }()

    /// Format for relative time (e.g., "2 hours ago")
    nonisolated(unsafe) static let relative: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter
    }()

    // MARK: - Helper Methods

    /// Decode ISO 8601 date string from API response
    static func decodeISO8601(_ dateString: String) -> Date? {
        iso8601.date(from: dateString)
    }

    /// Encode date to ISO 8601 format for API request
    static func encodeISO8601(_ date: Date) -> String {
        iso8601.string(from: date)
    }

    /// Format date for display in UI
    static func formatForDisplay(_ date: Date, style: DisplayStyle = .dateTime) -> String {
        switch style {
        case .dateTime:
            return dateTime.string(from: date)
        case .dateOnly:
            return dateOnly.string(from: date)
        case .timeOnly:
            return timeOnly.string(from: date)
        case .relative:
            return relative.localizedString(for: date, relativeTo: Date())
        }
    }

    /// Display style options for date formatting
    enum DisplayStyle {
        case dateTime      // Full date and time
        case dateOnly      // Date only
        case timeOnly      // Time only
        case relative      // Relative time (e.g., "2 hours ago")
    }
}
