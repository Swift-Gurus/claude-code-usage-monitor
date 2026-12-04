/**
 solid-name: StatuslineSnippetPlacing
 solid-category: abstraction
 solid-description: Contract for inserting a tracking snippet right after the input line of a statusline script.
 */
protocol StatuslineSnippetPlacing {
    func place(_ snippet: String, in content: String) -> String?
}
