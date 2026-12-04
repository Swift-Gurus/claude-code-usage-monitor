import Darwin

/**
 solid-name: PTYChannel
 solid-category: model
 solid-description: The two file descriptors of a pseudo terminal, the parent side the app reads and writes and the child side the process uses.
 */
struct PTYChannel {
    let parentFD: Int32
    let childFD: Int32
}
