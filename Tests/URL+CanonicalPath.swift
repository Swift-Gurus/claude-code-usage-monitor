import Foundation

extension URL {
    /// Path with symbolic links resolved, so temporary directory aliases compare equal.
    var canonicalPath: String {
        resolvingSymlinksInPath().path
    }
}
