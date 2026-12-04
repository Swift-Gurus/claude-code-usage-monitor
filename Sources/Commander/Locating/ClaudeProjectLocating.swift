import Foundation

/**
 solid-name: ClaudeProjectLocating
 solid-category: abstraction
 solid-description: Contract for resolving the Claude projects directory, a project's directory and a session transcript URL.
 */
protocol ClaudeProjectLocating {
    func projectsDirectory(overriding projectsDir: URL?) -> URL
    func projectDirectory(workingDir: String, projectsDir: URL?) -> URL
    func transcriptURL(sessionID: String, workingDir: String, projectsDir: URL?) -> URL
}

/**
 solid-name: ClaudeProjectLocator
 solid-category: service
 solid-description: Resolves project and transcript locations under the Claude projects directory, using a default directory when none is
   given and the encoded working directory as project folder name.
 */
struct ClaudeProjectLocator: ClaudeProjectLocating {
    private let defaultProjectsDir: URL
    private let pathEncoder: SessionPathEncoding

    init(defaultProjectsDir: URL, pathEncoder: SessionPathEncoding) {
        self.defaultProjectsDir = defaultProjectsDir
        self.pathEncoder = pathEncoder
    }

    func projectsDirectory(overriding projectsDir: URL?) -> URL {
        projectsDir ?? defaultProjectsDir
    }

    func projectDirectory(workingDir: String, projectsDir: URL?) -> URL {
        projectsDirectory(overriding: projectsDir)
            .appendingPathComponent(pathEncoder.encodeProjectPath(workingDir))
    }

    func transcriptURL(sessionID: String, workingDir: String, projectsDir: URL?) -> URL {
        projectDirectory(workingDir: workingDir, projectsDir: projectsDir)
            .appendingPathComponent("\(sessionID).jsonl")
    }
}
