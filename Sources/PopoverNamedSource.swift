/**
 solid-name: PopoverNamedSource
 solid-category: model
 solid-description: A source's display name and icon paired with its stats, for one breakdown row of the popover.
 */
struct PopoverNamedSource {
    let name: String
    let icon: String
    let source: SourceStats
}
