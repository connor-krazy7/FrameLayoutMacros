import SwiftSyntax
import SwiftSyntaxMacros

/// A marker read by `FLLayoutIdentifiableMacro`. A macro must declare a role, so it takes `peer` and
/// returns nothing — the shape `@ObservationIgnored` uses beside `@Observable`.
public struct FLLayoutNeutralMacro: PeerMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        guard let property = declaration.as(VariableDeclSyntax.self) else {
            throw FLMacroError.neutralOnNonProperty
        }

        guard property.bindings.contains(where: { $0.accessorBlock == nil }) else {
            throw FLMacroError.neutralOnComputedProperty
        }

        return []
    }
}
