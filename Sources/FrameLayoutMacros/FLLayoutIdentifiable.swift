/// Generates `isLayoutEquivalent(to:)` and `hashLayoutIdentity(into:)` over the stored properties this
/// type keeps, skipping every one marked `@FLLayoutNeutral`.
///
/// The type already conforms — `FLView` and `FLNode` refine `FLLayoutEquatable` — so this replaces the
/// default rather than adding a conformance. Forgetting it leaves the sound default, which is `==`.
///
/// Each kept property is compared with `isLayoutEquivalent(to:)` rather than `==`, so a stored type that
/// narrows internally keeps narrowing here. A property whose type does not conform to `FLLayoutEquatable`
/// is a compile error at that property, fixed by a one-line conformance.
@attached(member, names: named(isLayoutEquivalent(to:)), named(hashLayoutIdentity(into:)))
public macro FLLayoutIdentifiable() = #externalMacro(
    module: "FrameLayoutMacrosPlugin",
    type: "FLLayoutIdentifiableMacro"
)
