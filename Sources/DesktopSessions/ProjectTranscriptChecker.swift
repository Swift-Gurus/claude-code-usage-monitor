import Foundation

/**
 solid-name: ProjectTranscriptChecker
 solid-category: service
 solid-description: Checks that the transcript of a desktop session exists in the default Claude projects folder, under the encoded working
   directory.
 */
struct ProjectTranscriptChecker: DesktopSessionTranscriptChecking {
    private let projects: ClaudeProjectLocating
    private let fileSystem: FileSystemProviding

    init(projects: ClaudeProjectLocating, fileSystem: FileSystemProviding) {
        self.projects = projects
        self.fileSystem = fileSystem
    }

    func hasTranscript(for session: DesktopSession) -> Bool {
        // 9. validating if desctop session have claude project sessions
        // if path or, extension changes -> this whole algorythm changes
        let transcript = projects.transcriptURL(sessionID: session.cliSessionID, workingDir: session.cwd, projectsDir: nil)
        return fileSystem.fileExists(atPath: transcript.path)
    }
}
