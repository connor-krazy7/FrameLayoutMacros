#if os(macOS)

import FrameLayoutMacrosPlugin
import MacroTesting
import Testing

/// Snapshots of the emitted source. These pin the **text**, which is not the same as pinning that it
/// compiles: because this package does not import `FrameLayout`, nothing here type-checks the expansion
/// against the protocol it targets. Rename `hashLayoutIdentity` in the core and every snapshot below
/// still matches while every consumer breaks. `FLLayoutIdentifiableCompilationTests` is what closes that.
@Suite(
    .macros(["FLLayoutIdentifiable": FLLayoutIdentifiableMacro.self, "FLLayoutNeutral": FLLayoutNeutralMacro.self])
)
struct FLLayoutIdentifiableExpansionTests {
    @Test("every stored property is kept when nothing is marked")
    func keepsEverythingByDefault() {
        assertMacro {
            """
            @FLLayoutIdentifiable
            struct Row {
                let message: String
                let count: Int
            }
            """
        } expansion: {
            """
            struct Row {
                let message: String
                let count: Int

                func isLayoutEquivalent(to other: Self) -> Bool {
                    message.isLayoutEquivalent(to: other.message)
                            && count.isLayoutEquivalent(to: other.count)
                }

                func hashLayoutIdentity(into hasher: inout Hasher) {
                    message.hashLayoutIdentity(into: &hasher)
                    count.hashLayoutIdentity(into: &hasher)
                }
            }
            """
        }
    }

    @Test("a marked property is left out of both")
    func dropsMarkedProperties() {
        assertMacro {
            """
            @FLLayoutIdentifiable
            struct Row {
                let message: String
                @FLLayoutNeutral let bubbleColour: UIColor
            }
            """
        } expansion: {
            """
            struct Row {
                let message: String
                let bubbleColour: UIColor

                func isLayoutEquivalent(to other: Self) -> Bool {
                    message.isLayoutEquivalent(to: other.message)
                }

                func hashLayoutIdentity(into hasher: inout Hasher) {
                    message.hashLayoutIdentity(into: &hasher)
                }
            }
            """
        }
    }

    @Test("a computed property is never in the key")
    func skipsComputedProperties() {
        assertMacro {
            """
            @FLLayoutIdentifiable
            struct Row {
                let message: String
                var shouted: String { message.uppercased() }
            }
            """
        } expansion: {
            """
            struct Row {
                let message: String
                var shouted: String { message.uppercased() }

                func isLayoutEquivalent(to other: Self) -> Bool {
                    message.isLayoutEquivalent(to: other.message)
                }

                func hashLayoutIdentity(into hasher: inout Hasher) {
                    message.hashLayoutIdentity(into: &hasher)
                }
            }
            """
        }
    }

    // Everything neutral is a legitimate answer, not a degenerate one: `FLColor` narrows to nothing in
    // the core for the same reason.
    @Test("a type whose every property is neutral is equivalent to itself throughout")
    func everythingNeutral() {
        assertMacro {
            """
            @FLLayoutIdentifiable
            struct Swatch {
                @FLLayoutNeutral let colour: UIColor
            }
            """
        } expansion: {
            """
            struct Swatch {
                let colour: UIColor

                func isLayoutEquivalent(to other: Self) -> Bool {
                    true
                }

                func hashLayoutIdentity(into hasher: inout Hasher) {

                }
            }
            """
        }
    }

    // The reason is the marker, not the generator: an associated value has no attribute position, so
    // `@FLLayoutNeutral` could not be written there even if cases were walked.
    @Test("an enum is refused, because a case has nowhere to carry the mark")
    func refusesEnums() {
        assertMacro {
            """
            @FLLayoutIdentifiable
            enum Either {
                case left
            }
            """
        } diagnostics: {
            """
            @FLLayoutIdentifiable
            ┬────────────────────
            ╰─ 🛑 @FLLayoutIdentifiable applies to a struct. An enum's data lives in associated values, which have no attribute position, so @FLLayoutNeutral could not be written there even with a generator that walked cases — and without marking there is nothing to generate but ==. A class is not a description, and Self-based equality is unsound under inheritance. Hand-write the pair.
            enum Either {
                case left
            }
            """
        }
    }
}

#endif
