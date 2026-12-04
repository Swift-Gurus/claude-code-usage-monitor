/**
 solid-name: CodexContentNormalizerFactory
 solid-category: factory
 solid-description: Creates the Codex content normalizer and tool result attacher shared by event and response handlers.
 */
struct CodexContentNormalizerFactory {
    func makeContentNormalizer() -> CodexEventContentNormalizing {
        let textNormalizer = WhitespaceTextNormalizer()
        return CodexEventContentNormalizer(
            textNormalizer: textNormalizer,
            toolResultFormatter: CodexToolResultFormatter(
                textNormalizer: textNormalizer,
                metadataRenderer: MetadataTextRenderer()
            ),
            eventRenderer: CodexRolloutEventRenderer(
                textNormalizer: textNormalizer,
                textContentResolver: CodexTextContentResolver(),
                ignoredEventTypes: [
                    "agent_message",
                    "exec_command_end",
                    "patch_apply_end",
                    "task_complete",
                    "task_started",
                    "thread_name_updated",
                    "token_count",
                    "user_message"
                ]
            )
        )
    }

    func makeResultAttacher() -> CodexToolResultAttaching {
        CodexToolResultAttacher(messageRebuilder: CodexToolResultMessageRebuilder())
    }
}
