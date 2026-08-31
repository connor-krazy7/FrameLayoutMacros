import SwiftCompilerPlugin
import SwiftSyntaxMacros

@main
struct FrameLayoutMacrosPlugin: CompilerPlugin {
    let providingMacros: [Macro.Type] = [
        FLLayoutIdentifiableMacro.self,
        FLLayoutNeutralMacro.self,
    ]
}
