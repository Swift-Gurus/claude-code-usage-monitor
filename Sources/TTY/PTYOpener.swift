import Darwin

/**
 solid-name: PTYOpener
 solid-category: service
 solid-description: Opens a pseudo terminal with openpty and sizes it to the configured columns and rows.
 */
struct PTYOpener: PTYOpening {
    private let columns: UInt16
    private let rows: UInt16

    init(columns: UInt16, rows: UInt16) {
        self.columns = columns
        self.rows = rows
    }

    func openChannel() -> PTYChannel? {
        var parentFD: Int32 = 0
        var childFD: Int32 = 0
        guard openpty(&parentFD, &childFD, nil, nil, nil) == 0 else {
            return nil
        }
        var size = winsize()
        size.ws_col = columns
        size.ws_row = rows
        _ = ioctl(parentFD, TIOCSWINSZ, &size)
        return PTYChannel(parentFD: parentFD, childFD: childFD)
    }
}
