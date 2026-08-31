# FrameLayoutMacros

Opt-in sugar for [FrameLayout](https://github.com/connor-krazy7/FrameLayout): mark the properties of
your own composites that change no geometry, and they stop reaching the layout cache key.

```swift
import FrameLayout
import FrameLayoutMacros

@FLLayoutIdentifiable
struct MessageRow: FLView {
    let message: Message
    @FLLayoutNeutral let bubbleColour: UIColor
    @FLLayoutNeutral let corners: FLCorners

    var body: some FLNode {
        FLText(message.text)
            .padding(10)
            .background(bubbleColour, in: .roundedRectangle(16), corners: corners)
    }
}
```

A bubble's colour and its corner set are **data** — the colour depends on the sender, the corners on the
neighbouring messages — so both change on a message arriving, and both would otherwise re-measure the
row. Marked, they cost nothing: two rows differing only in colour are one cache entry.

`==` is untouched, so a `UICollectionViewDiffableDataSource` still sees the change and still re-renders
the cell. Layout identity and value equality are different questions; this narrows only the first.

## Installation

```swift
.package(url: "https://github.com/connor-krazy7/FrameLayoutMacros", from: "0.1.0"),
```

Separate from `FrameLayout` on purpose. This package pulls swift-syntax and a compiler plugin, which is
a real cost — a multi-minute clean build. Depend on it only if you want the attributes; `FrameLayout`
itself stays dependency-free, and its own types already narrow without any of this.

iOS 17+, Swift 6.

## What it generates

For every stored property not marked:

```swift
func isLayoutEquivalent(to other: Self) -> Bool { … }
func hashLayoutIdentity(into hasher: inout Hasher) { … }
```

Each kept property is compared with `isLayoutEquivalent(to:)` rather than `==`, so a stored type that
narrows internally — `FLAttributedString`, say — keeps narrowing here. A property whose type does not
conform to `FLLayoutEquatable` is a compile error at that property; add the one-line conformance.

Forgetting `@FLLayoutIdentifiable` leaves the sound default, which is `==`. Forgetting a
`@FLLayoutNeutral` costs a missed cache hit. Marking something that *does* affect layout is the one
unsound direction, and nothing checks it — mark only what is applied at update.

Structs only.
