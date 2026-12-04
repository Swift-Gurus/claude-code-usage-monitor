import Foundation

/**
 solid-name: ProjectRootResolving
 solid-category: abstraction
 solid-description: Contract for resolving the project root directory that owns a session transcript.
 */
protocol ProjectRootResolving {
    func resolveProjectRoot(workingDir: String, sessionID: String, projectsDir: URL?) -> String
}

/**
 solid-name: ProjectRootResolver
 solid-category: service
 solid-description: Walks up from a working directory until it finds the directory whose encoded project folder contains the session
   transcript, because Claude Code's statusline may report a subdirectory instead of the project root.
 */
struct ProjectRootResolver: ProjectRootResolving {
    private let projects: ClaudeProjectLocating
    private let fileSystem: FileSystemProviding

    init(projects: ClaudeProjectLocating, fileSystem: FileSystemProviding) {
        self.projects = projects
        self.fileSystem = fileSystem
    }

    func resolveProjectRoot(workingDir: String, sessionID: String, projectsDir: URL?) -> String {
        var path = workingDir
        while path.count > 1 {
            let transcript = projects.transcriptURL(sessionID: sessionID, workingDir: path, projectsDir: projectsDir)
            if fileSystem.fileExists(atPath: transcript.path) {
                return path
            }
            path = URL(fileURLWithPath: path).deletingLastPathComponent().path
        }
        return workingDir
    }
}
