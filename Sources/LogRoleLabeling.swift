/**
 solid-name: LogRoleLabeling
 solid-category: abstraction
 solid-description: Contract for choosing the display label of a log message author.
 */
protocol LogRoleLabeling {
    func roleLabel(_ msg: LogMessage) -> String
}
