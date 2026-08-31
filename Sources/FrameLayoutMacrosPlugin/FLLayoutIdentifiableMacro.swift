import SwiftSyntax
import SwiftSyntaxMacros

public struct FLLayoutIdentifiableMacro: MemberMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        guard declaration.is(StructDeclSyntax.self) else {
            throw FLMacroError.identifiableOnNonStruct
        }

        let kept = declaration.memberBlock.members
            .compactMap { $0.decl.as(VariableDeclSyntax.self) }
            .filter(\.isStoredProperty)
            .filter { !$0.isMarkedLayoutNeutral }
            .flatMap(\.storedNames)

        return [
            equivalence(over: kept),
            hashing(over: kept),
        ]
    }

    private static func equivalence(over names: [String]) -> DeclSyntax {
        guard names.isEmpty == false else {
            return "func isLayoutEquivalent(to other: Self) -> Bool { true }"
        }

        let comparisons = names
            .map { "\($0).isLayoutEquivalent(to: other.\($0))" }
            .joined(separator: "\n            && ")

        return """
            func isLayoutEquivalent(to other: Self) -> Bool {
                \(raw: comparisons)
            }
            """
    }

    private static func hashing(over names: [String]) -> DeclSyntax {
        let combines = names
            .map { "\($0).hashLayoutIdentity(into: &hasher)" }
            .joined(separator: "\n    ")

        return """
            func hashLayoutIdentity(into hasher: inout Hasher) {
                \(raw: combines)
            }
            """
    }
}

// MARK: - Helpers

private extension VariableDeclSyntax {
    /// A computed property is derived from the stored ones, so comparing it asks the same question
    /// twice.
    var isStoredProperty: Bool {
        bindings.allSatisfy { binding in
            switch binding.accessorBlock?.accessors {
            case .none: true
            // `willSet`/`didSet` leave the property stored.
            case let .accessors(accessors): accessors.allSatisfy(\.isObserver)
            case .getter: false
            }
        }
    }

    /// Matched on the written attribute name, since a macro sees syntax and resolves nothing. An aliased
    /// or fully-qualified spelling is not recognised.
    var isMarkedLayoutNeutral: Bool {
        attributes.contains { attribute in
            attribute.as(AttributeSyntax.self)?
                .attributeName.as(IdentifierTypeSyntax.self)?
                .name.text == "FLLayoutNeutral"
        }
    }

    var storedNames: [String] {
        bindings.compactMap {
            $0.pattern.as(IdentifierPatternSyntax.self)?.identifier.text
        }
    }
}

private extension AccessorDeclListSyntax.Element {
    var isObserver: Bool {
        accessorSpecifier.tokenKind == .keyword(.willSet)
            || accessorSpecifier.tokenKind == .keyword(.didSet)
    }
}
