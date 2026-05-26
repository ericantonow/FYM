import Foundation

struct SessionLog: Identifiable, Codable, Equatable {
    let id: UUID
    let startedAt: Date
    let endedAt: Date
    let durationSeconds: Int

    var durationMinutes: Int {
        max(0, durationSeconds / 60)
    }

    var timeOfDay: String {
        startedAt.formatted(date: .omitted, time: .shortened)
    }

    var day: String {
        startedAt.formatted(date: .abbreviated, time: .omitted)
    }

    var dayWithoutYear: String {
        let formatter = DateFormatter()
        formatter.setLocalizedDateFormatFromTemplate("MMM d")
        return formatter.string(from: startedAt)
    }
}
