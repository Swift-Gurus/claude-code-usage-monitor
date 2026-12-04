import Foundation

/**
 solid-name: AgentReloadRequestMaking
 solid-category: abstraction
 solid-description: Contract for snapshotting the main thread state of a reload. Callers must be on the main thread.
 */
protocol AgentReloadRequestMaking {
    func makeRequest(accounts: [Account]) -> AgentReloadRequest
}
