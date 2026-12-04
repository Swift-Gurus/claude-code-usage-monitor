/// Pure display values for one rate-limit window row; nil when the window has no usage data.
struct RateLimitRowDisplay {
    let label: String
    let percent: Double
    let resetsInLabel: String

    init?(window: RateLimitWindow?, label: String) {
        guard let window, let usedPercent = window.usedPercentage else {
            return nil
        }
        self.label = label
        percent = usedPercent
        resetsInLabel = window.resetsInText.map { "resets \($0)" } ?? ""
    }
}
