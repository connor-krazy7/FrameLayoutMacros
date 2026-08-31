import FrameLayoutMacros

// A scratch target for seeing the macros applied: expand them in Xcode, or `swift run Background` to
// check the generated code compiles and behaves.
//
// It cannot import FrameLayout — an executable builds for the host and FrameLayout is UIKit-only — so
// the protocol below is a stand-in with the same shape. That makes this a demonstration of the
// *generator*, not of integration; `FLLayoutIdentifiableCompilationTests` covers the real thing against
// the real protocol, on iOS.
protocol FLLayoutEquatable: Hashable {
    func isLayoutEquivalent(to other: Self) -> Bool
    func hashLayoutIdentity(into hasher: inout Hasher)
}

extension FLLayoutEquatable {
    func isLayoutEquivalent(to other: Self) -> Bool { self == other }

    func hashLayoutIdentity(into hasher: inout Hasher) { hash(into: &hasher) }
}

extension String: FLLayoutEquatable {}
extension Int: FLLayoutEquatable {}

struct Colour: FLLayoutEquatable {
    let name: String
}

@FLLayoutIdentifiable
struct MessageRow: FLLayoutEquatable {
    let text: String
    let senderID: Int
    @FLLayoutNeutral let bubbleColour: Colour
}

func identityHash(of value: some FLLayoutEquatable) -> Int {
    var hasher = Hasher()
    value.hashLayoutIdentity(into: &hasher)

    return hasher.finalize()
}

let blue = MessageRow(text: "hello", senderID: 1, bubbleColour: Colour(name: "blue"))
let red = MessageRow(text: "hello", senderID: 1, bubbleColour: Colour(name: "red"))
let other = MessageRow(text: "goodbye", senderID: 1, bubbleColour: Colour(name: "blue"))

print("colour differs, layout identity does not:", blue.isLayoutEquivalent(to: red))
print("  and the identity hashes agree:        ", identityHash(of: blue) == identityHash(of: red))
print("  while == still separates them:        ", blue != red)
print("text differs, so layout identity does:  ", blue.isLayoutEquivalent(to: other) == false)
