/**
 solid-name: StatuslineInputLinePlacer
 solid-category: utility
 solid-description: Inserts the tracking snippet on the line after the input=$(cat) line and reports when the script has no such line.
 */
struct StatuslineInputLinePlacer: StatuslineSnippetPlacing {
    func place(_ snippet: String, in content: String) -> String? {
        guard let range = content.range(of: "input=$(cat)") else {
            return nil
        }
        var result = content
        let insertionPoint = content[range.upperBound...].hasPrefix("\n")
            ? content.index(range.upperBound, offsetBy: 1)
            : range.upperBound
        result.insert(contentsOf: "\n" + snippet + "\n", at: insertionPoint)
        return result
    }
}
