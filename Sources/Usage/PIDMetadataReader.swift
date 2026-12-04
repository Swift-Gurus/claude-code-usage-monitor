import Foundation

/**
 solid-name: PIDMetadataReader
 solid-category: crud
 solid-description: Reads the .project and .agent.json sidecar files of a day directory into per-PID project names and session IDs.
 */
struct PIDMetadataReader {
    func metadata(in files: [URL]) -> PIDMetadata {
        PIDMetadata(projects: projects(in: files), sessions: sessions(in: files))
    }

    private func projects(in files: [URL]) -> [String: String] {
        var pidToProject: [String: String] = [:]
        for file in files where file.pathExtension == "project" {
            guard let raw = try? String(contentsOf: file, encoding: .utf8) else { continue }
            let pid = file.deletingPathExtension().lastPathComponent
            let path = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            pidToProject[pid] = path.split(separator: "/").last.map(String.init) ?? ""
        }
        return pidToProject
    }

    private func sessions(in files: [URL]) -> [String: String] {
        var pidToSession: [String: String] = [:]
        for file in files where file.lastPathComponent.hasSuffix(".agent.json") {
            let pid = file.lastPathComponent
                .replacingOccurrences(of: ".agent.json", with: "")
            guard let data = try? Data(contentsOf: file),
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let sid = json["session_id"] as? String, !sid.isEmpty else { continue }
            pidToSession[pid] = sid
        }
        return pidToSession
    }
}
