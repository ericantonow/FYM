import Foundation
import SwiftUI

final class TimerStore: ObservableObject {
    private let logsKey = "fym.session.logs"

    @Published var logs: [SessionLog] = []
    @Published var startedAt = Date()
    @Published var endedAt: Date?
    @Published var now = Date()
    @Published var hasLeftAppSinceStarting = false

    init() {
        loadLogs()
        startFreshSession()
    }

    var isRunning: Bool {
        endedAt == nil
    }

    var elapsedSeconds: Int {
        let end = endedAt ?? now
        return max(0, Int(end.timeIntervalSince(startedAt)))
    }

    var elapsedMinutes: Int {
        elapsedSeconds / 60
    }

    var latestLog: SessionLog? {
        logs.first
    }

    func startFreshSession() {
        startedAt = Date()
        endedAt = nil
        now = Date()
        hasLeftAppSinceStarting = false
    }

    func tick() {
        guard isRunning else { return }
        now = Date()
    }

    func markLeftApp() {
        guard isRunning else { return }
        hasLeftAppSinceStarting = true
    }

    func stopIfReturningToApp() {
        guard isRunning, hasLeftAppSinceStarting else { return }
        stop()
    }

    func stop() {
        guard isRunning else { return }

        let finishedAt = Date()
        endedAt = finishedAt
        now = finishedAt

        let log = SessionLog(
            id: UUID(),
            startedAt: startedAt,
            endedAt: finishedAt,
            durationSeconds: max(0, Int(finishedAt.timeIntervalSince(startedAt)))
        )

        logs.insert(log, at: 0)
        saveLogs()
    }

    private func loadLogs() {
        guard let data = UserDefaults.standard.data(forKey: logsKey) else { return }

        do {
            logs = try JSONDecoder().decode([SessionLog].self, from: data)
        } catch {
            logs = []
        }
    }

    private func saveLogs() {
        do {
            let data = try JSONEncoder().encode(logs)
            UserDefaults.standard.set(data, forKey: logsKey)
        } catch {
            print("Could not save FYM logs: \(error)")
        }
    }
}
