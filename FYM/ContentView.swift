import SwiftUI

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var store = TimerStore()

    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.04, green: 0.09, blue: 0.08),
                    Color(red: 0.03, green: 0.03, blue: 0.04)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            if store.isRunning {
                StartScreen(minutes: store.elapsedMinutes)
            } else {
                StopScreen(logs: store.logs) {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        store.startFreshSession()
                    }
                }
            }
        }
        .animation(.easeInOut(duration: 0.2), value: store.isRunning)
        .onReceive(ticker) { _ in
            store.tick()
        }
        .onChange(of: scenePhase) { _, newPhase in
            switch newPhase {
            case .active:
                store.stopIfReturningToApp()
            case .inactive, .background:
                store.markLeftApp()
            @unknown default:
                break
            }
        }
    }
}

private struct StartScreen: View {
    let minutes: Int

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            GreenLight()

            TimerReadout(minutes: minutes, accessibilityLabel: "\(minutes) mins")

            Text("Your mind is free\nPut down your phone")
                .font(.title2.weight(.semibold))
                .multilineTextAlignment(.center)
                .lineSpacing(8)
                .foregroundStyle(.white)
                .padding(.horizontal, 28)

            Spacer()
            Spacer()
        }
    }
}

private struct StopScreen: View {
    let logs: [SessionLog]
    let onStartAgain: () -> Void

    private var latestLog: SessionLog? {
        logs.first
    }

    var body: some View {
        VStack(spacing: 26) {
            Spacer()

            VStack(spacing: 28) {
                OrangeLight()

                VStack(spacing: 6) {
                    Text("you lasted")
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(.white)

                    TimerReadout(
                        minutes: latestLog?.durationMinutes ?? 0,
                        accessibilityLabel: "\(latestLog?.durationMinutes ?? 0) mins"
                    )
                }
            }
            .frame(maxWidth: .infinity)

            Button(action: onStartAgain) {
                Text("Begin Again")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
            }
            .buttonStyle(.borderedProminent)
            .tint(Color(red: 1.0, green: 0.74, blue: 0.45))
            .foregroundStyle(.black)
            .padding(.horizontal, 32)
            .padding(.top, 18)

            SessionStatsView(logs: logs)
        }
    }
}

private struct GreenLight: View {
    var body: some View {
        Circle()
            .fill(Color(red: 0.35, green: 1.0, blue: 0.42))
            .frame(width: 22, height: 22)
            .shadow(color: Color(red: 0.35, green: 1.0, blue: 0.42).opacity(0.9), radius: 18)
            .accessibilityLabel("Green light")
    }
}

private struct OrangeLight: View {
    var body: some View {
        Circle()
            .fill(Color(red: 1.0, green: 0.58, blue: 0.22))
            .frame(width: 22, height: 22)
            .shadow(color: Color(red: 1.0, green: 0.58, blue: 0.22).opacity(0.9), radius: 18)
            .accessibilityLabel("Orange light")
    }
}

private struct TimerReadout: View {
    let minutes: Int
    let accessibilityLabel: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text("\(minutes)")
                .font(.system(size: 112, weight: .semibold, design: .rounded))
                .monospacedDigit()

            Text("mins")
                .font(.title.weight(.semibold))
                .foregroundStyle(.white.opacity(0.68))
        }
        .foregroundStyle(.white)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel)
    }
}

private struct SessionStatsView: View {
    let logs: [SessionLog]

    private var topLogs: [SessionLog] {
        Array(logs.sorted { $0.durationSeconds > $1.durationSeconds }.prefix(5))
    }

    private var lastLogs: [SessionLog] {
        Array(logs.prefix(5))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                StatBlock(title: "Recent times") {
                    if lastLogs.isEmpty {
                        Text("No saved sessions yet")
                    } else {
                        VStack(alignment: .center, spacing: 6) {
                            ForEach(lastLogs) { log in
                                Text(recentSessionSummary(log))
                                    .foregroundStyle(log.id == logs.first?.id ? Color(red: 0.35, green: 1.0, blue: 0.42) : .white.opacity(0.68))
                            }
                        }
                    }
                }

                StatBlock(title: "Best times") {
                    if topLogs.isEmpty {
                        Text("No saved sessions yet")
                    } else {
                        VStack(alignment: .center, spacing: 6) {
                            ForEach(topLogs) { log in
                                Text(sessionSummary(log))
                                    .foregroundStyle(log.id == logs.first?.id ? Color(red: 0.35, green: 1.0, blue: 0.42) : .white.opacity(0.68))
                            }
                        }
                    }
                }
            }
            .font(.footnote)
            .padding(.horizontal, 28)
            .padding(.bottom, 24)
        }
    }

    private func sessionSummary(_ log: SessionLog?) -> String {
        guard let log else { return "No saved sessions yet" }
        return "\(log.durationMinutes) mins • \(log.dayWithoutYear) • \(log.timeOfDay)"
    }

    private func recentSessionSummary(_ log: SessionLog?) -> String {
        guard let log else { return "No saved sessions yet" }
        return "\(log.durationMinutes) mins • \(log.timeOfDay)"
    }
}

private struct StatBlock<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.caption.weight(.semibold))
                .textCase(.uppercase)
                .foregroundStyle(.white.opacity(0.45))

            content
        }
    }
}
