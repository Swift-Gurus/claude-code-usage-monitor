import Foundation

/**
 solid-name: AgentReloadRequestBuilder
 solid-category: service
 solid-description: Snapshots everything a reload reads from the main thread, so AppKit and observable state stay off the background queue.
   It picks the day key for reporting, copies the Codex agent cache and scans desktop sessions.
 */
struct AgentReloadRequestBuilder: AgentReloadRequestMaking {
    private let clock: CurrentDateProviding
    private let days: DayFormatting
    private let codexAgents: CodexAgentCaching
    private let desktopSessions: DesktopSessionScanning

    init(
        clock: CurrentDateProviding,
        days: DayFormatting,
        codexAgents: CodexAgentCaching,
        desktopSessions: DesktopSessionScanning
    ) {
        self.clock = clock
        self.days = days
        self.codexAgents = codexAgents
        self.desktopSessions = desktopSessions
    }

    func makeRequest(accounts: [Account]) -> AgentReloadRequest {
        // 3. Chosing format for reporting day
        let day = days.dayString(from: clock.currentDate())
        // desktopSessions is fetched on the calling (main) thread since NSWorkspace requires it
        return AgentReloadRequest(
            accounts: accounts,
            codexAgents: codexAgents.agents,
            desktopSessions: desktopSessions.findActiveSessions(),
            day: day
        )
    }
}
