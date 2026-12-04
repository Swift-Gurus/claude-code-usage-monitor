/**
 solid-name: ExitPlanModeToolDecoder
 solid-category: service
 solid-description: Decodes the input of the ExitPlanMode tool into plan data.
 */
struct ExitPlanModeToolDecoder: ToolDataDecoding {
    func decode(_ input: ToolInput) -> ToolData {
        .exitPlanMode(ExitPlanModeToolData(plan: input.string("plan")))
    }
}
