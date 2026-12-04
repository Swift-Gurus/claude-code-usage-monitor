/**
 solid-name: HookDataParserFactory
 solid-category: factory
 solid-description: Creates the hook data parser by registering one attachment decoder per hook attachment type.
 */
struct HookDataParserFactory {
    func makeParser() -> HookDataParser {
        HookDataParser(decodersByType: [
            "hook_success": HookSuccessDecoder(),
            "hook_blocking_error": HookBlockingErrorDecoder(),
            "hook_system_message": HookSystemMessageDecoder(),
            "hook_cancelled": HookCancelledDecoder()
        ])
    }
}
