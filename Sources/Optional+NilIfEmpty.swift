extension String? {
    /// The text itself, or nil when it is missing or empty.
    var nilIfEmpty: String? {
        (self?.isEmpty ?? true) ? nil : self
    }
}
