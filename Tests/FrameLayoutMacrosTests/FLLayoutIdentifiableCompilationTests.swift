#if canImport(UIKit)

import FrameLayout
import FrameLayoutMacros
import Testing
import UIKit

@FLLayoutIdentifiable
private struct Bubble: FLView {
    let text: String
    @FLLayoutNeutral let colour: UIColor
    @FLLayoutNeutral let corners: FLCorners

    var body: some FLNode {
        FLText(text)
            .padding(10)
            .background(colour, in: .roundedRectangle(16), corners: corners)
    }
}

/// The half the expansion snapshots cannot cover. This target imports `FrameLayout`, so the generated
/// methods are type-checked against `FLLayoutEquatable` — a change to the protocol fails here rather
/// than in a consumer's build.
@Suite("Generated layout identity")
struct FLLayoutIdentifiableCompilationTests {
    private static let context = FLContext(width: 200)

    @Test("a marked property is out of layout identity but still in equality")
    func neutralPropertiesAreDropped() {
        let blue = Bubble(text: "hello", colour: .systemBlue, corners: .all)
        let red = Bubble(text: "hello", colour: .systemRed, corners: .top)

        #expect(blue.isLayoutEquivalent(to: red))
        #expect(blue != red, "value equality still separates them, so a diff still sees the change")
    }

    @Test("a kept property still separates")
    func keptPropertiesSeparate() {
        let hello = Bubble(text: "hello", colour: .systemBlue, corners: .all)
        let goodbye = Bubble(text: "goodbye and then some more words", colour: .systemBlue, corners: .all)

        #expect(hello.isLayoutEquivalent(to: goodbye) == false)
    }

    @Test("layout-equivalent values hash alike and produce equal layouts")
    func theContractHolds() {
        let blue = Bubble(text: "hello", colour: .systemBlue, corners: .all)
        let red = Bubble(text: "hello", colour: .systemRed, corners: .top)

        var first = Hasher()
        blue.hashLayoutIdentity(into: &first)

        var second = Hasher()
        red.hashLayoutIdentity(into: &second)

        #expect(first.finalize() == second.finalize())
        #expect(blue.node.layout(in: Self.context) == red.node.layout(in: Self.context))
    }

    // What the macro is for, measured through the cache a consumer is told to build.
    @Test("a colour and a corner set cost no cache entry")
    func neutralPropertiesCostNoEntry() {
        let cache = FLLayoutCache<FLComposed<Bubble>>()

        _ = cache.layout(for: Bubble(text: "hello", colour: .systemBlue, corners: .all).node, in: Self.context)
        _ = cache.layout(for: Bubble(text: "hello", colour: .systemRed, corners: .top).node, in: Self.context)

        #expect(cache.count == 1)
    }
}

#endif
