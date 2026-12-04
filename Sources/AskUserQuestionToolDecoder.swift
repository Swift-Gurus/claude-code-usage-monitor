/**
 solid-name: AskUserQuestionToolDecoder
 solid-category: service
 solid-description: Decodes the input of the AskUserQuestion tool into questions with their selectable options.
 */
struct AskUserQuestionToolDecoder: ToolDataDecoding {
    func decode(_ input: ToolInput) -> ToolData {
        .askUserQuestion(AskUserQuestionToolData(questions: input.dictionaries("questions").map(question)))
    }

    private func question(from raw: [String: Any]) -> ToolQuestion {
        ToolQuestion(
            question: raw["question"] as? String ?? "",
            header: raw["header"] as? String ?? "",
            options: ToolInput(raw).dictionaries("options").map(option),
            multiSelect: raw["multiSelect"] as? Bool ?? false
        )
    }

    private func option(from raw: [String: Any]) -> ToolQuestionOption {
        ToolQuestionOption(label: raw["label"] as? String ?? "", description: raw["description"] as? String ?? "")
    }
}
