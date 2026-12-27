#if DEBUG
extension FrameFixture {
    var startingToolboxTool: ToolboxTool? {
        guard let startingTool else { return nil }
        guard let tool = ToolboxTool(rawValue: startingTool) else {
            fatalError("The frame fixture names a Toolbox tool that does not exist: \(startingTool)")
        }
        return tool
    }
}
#endif
