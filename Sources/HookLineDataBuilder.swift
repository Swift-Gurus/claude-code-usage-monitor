/**
 solid-name: HookLineDataBuilding
 solid-category: abstraction
 solid-description: Contract for turning a recognized hook line into a hook chip, when the line kind produces one.
 */
protocol HookLineDataBuilding {
    func hookData(for kind: HookLineKind, raw: [String: Any]) -> HookToolData?
}

/**
 solid-name: HookLineDataBuilder
 solid-category: service
 solid-description: Routes each recognized hook line kind to the builder that makes its chip, yielding nothing for stop hook summaries.
 */
struct HookLineDataBuilder: HookLineDataBuilding {
    private let progressBuilder: HookProgressDataBuilding
    private let additionalContextBuilder: HookAdditionalContextDataBuilding
    private let attachmentParser: HookDataParsing

    init(
        progressBuilder: HookProgressDataBuilding,
        additionalContextBuilder: HookAdditionalContextDataBuilding,
        attachmentParser: HookDataParsing
    ) {
        self.progressBuilder = progressBuilder
        self.additionalContextBuilder = additionalContextBuilder
        self.attachmentParser = attachmentParser
    }

    func hookData(for kind: HookLineKind, raw: [String: Any]) -> HookToolData? {
        switch kind {
        case .progress:
            progressBuilder.progressHookData(from: raw)

        case .additionalContext:
            additionalContextBuilder.additionalContextHookData(from: raw["attachment"] as? [String: Any] ?? [:])

        case let .attachment(attType, att):
            attachmentParser.parse(attType: attType, att: att)

        case .stopHookSummary:
            nil
        }
    }
}
