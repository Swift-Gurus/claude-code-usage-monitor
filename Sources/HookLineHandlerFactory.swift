/**
 solid-name: HookLineHandlerFactory
 solid-category: factory
 solid-description: Creates the hook line handler by composing the recognizer, chip data builders, call factory, summary handler and attacher.
 */
struct HookLineHandlerFactory {
    func makeHandler() -> HookLineHandler {
        HookLineHandler(
            recognizer: HookLineRecognizer(),
            dataBuilder: makeDataBuilder(),
            hookCallFactory: HookCallFactory(),
            stopHookSummaryHandler: makeStopHookSummaryHandler(),
            hookAttacher: makeAttacher()
        )
    }

    func makeDataBuilder() -> HookLineDataBuilder {
        HookLineDataBuilder(
            progressBuilder: HookProgressDataBuilder(),
            additionalContextBuilder: HookAdditionalContextDataBuilder(),
            attachmentParser: HookDataParserFactory().makeParser()
        )
    }

    func makeStopHookSummaryHandler() -> StopHookSummaryHandler {
        StopHookSummaryHandler(
            summaryBuilder: StopHookSummaryBuilder(),
            constructor: HookMessageConstructor(
                completionBuilder: HookCompletionDataBuilder(),
                stopBuilder: HookStopDataBuilder(),
                hookCallFactory: HookCallFactory(),
                messageFactory: DefaultMessageFactory()
            )
        )
    }

    func makeAttacher() -> HookAttacher {
        HookAttacher(refManager: HookReferenceManager(), messageFactory: DefaultMessageFactory())
    }
}
