/**
 solid-name: SkillToolDecoder
 solid-category: service
 solid-description: Decodes the input of the Skill tool into skill tool data.
 */
struct SkillToolDecoder: ToolDataDecoding {
    func decode(_ input: ToolInput) -> ToolData {
        .skill(SkillToolData(name: input.string("skill"), arguments: input.string("args"), status: input.string("status")))
    }
}
