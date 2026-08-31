import Foundation

enum FLMacroError: String, Error, CustomStringConvertible {
    case identifiableOnNonStruct = """
        @FLLayoutIdentifiable applies to a struct. An enum's data lives in associated values, which have \
        no attribute position, so @FLLayoutNeutral could not be written there even with a generator that \
        walked cases — and without marking there is nothing to generate but ==. A class is not a \
        description, and Self-based equality is unsound under inheritance. Hand-write the pair.
        """
    case neutralOnNonProperty = "@FLLayoutNeutral marks a stored property."
    case neutralOnComputedProperty = """
        @FLLayoutNeutral marks a stored property. A computed one is derived from the stored ones and is \
        already absent from layout identity.
        """

    var description: String { rawValue }
}
