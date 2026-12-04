import Foundation

/**
 solid-name: SessionURLPicking
 solid-category: abstraction
 solid-description: Contract for asking the user to pick a session file or a folder.
 */
protocol SessionURLPicking {
    func pickSessionURL() -> URL?
}
