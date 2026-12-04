/**
 solid-name: HookDataParsing
 solid-category: abstraction
 solid-description: Contract for decoding hook attachment payloads into HookToolData.
 */
protocol HookDataParsing {
    func parse(attType: String, att: [String: Any]) -> HookToolData?
}

/**
 solid-name: HookDataParser
 solid-category: service
 solid-description: Decodes hook attachment dictionaries into HookToolData through the decoder registered for the attachment type, returning nil
   for unrecognized types.
 */
struct HookDataParser: HookDataParsing {
    private let decodersByType: [String: HookAttachmentDecoding]

    init(decodersByType: [String: HookAttachmentDecoding]) {
        self.decodersByType = decodersByType
    }

    func parse(attType: String, att: [String: Any]) -> HookToolData? {
        decodersByType[attType]?.hookData(from: att)
    }
}
