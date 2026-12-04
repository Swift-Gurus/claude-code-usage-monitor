import SwiftUI

/// "Open Session Logs" button in the popover's main view.
struct PopoverOpenSessionLogButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            OpenSessionLogButtonContent()
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    PopoverOpenSessionLogButton {}
}
