/// Marks a property as changing no geometry, so `@FLLayoutIdentifiable` leaves it out of layout identity.
/// Generates nothing on its own.
///
/// Forgetting it costs a missed merge. Marking a property that *does* affect layout is the unsound
/// direction, and nothing checks it — mark only what is applied at update.
@attached(peer)
public macro FLLayoutNeutral() = #externalMacro(
    module: "FrameLayoutMacrosPlugin",
    type: "FLLayoutNeutralMacro"
)
