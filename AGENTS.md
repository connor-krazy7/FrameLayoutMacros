# Agent Instructions

`@FLLayoutIdentifiable` and `@FLLayoutNeutral`: two attributes that generate a layout-identity
conformance for a consumer's own composite, so the properties that change no geometry stop reaching a
cache key. Sugar over what `FrameLayout` hand-writes for its own types.

## Why this is a separate package

`FrameLayout` has **zero dependencies** and keeps them. A macro means swift-syntax, a compiler plugin,
and — measured on this toolchain — a multi-minute clean build for anyone who opts in. SwiftPM resolves
at *package* scope, so two products in one package would still put swift-syntax in every consumer's
graph and version range. A separate package is the only shape where a consumer who does not want the
macro pays nothing.

## Where things live

| path | contents |
| --- | --- |
| `Sources/FrameLayoutMacros/` | the attributes a consumer types, one file each |
| `Sources/FrameLayoutMacrosPlugin/` | the compiler plugin: syntax in, source out |
| `Sources/Background/` | a scratch space with the macros applied, `make run-background` |
| `Tests/FrameLayoutMacrosTests/` | expansion snapshots and compilation tests |

`Background` builds for the host, so it cannot import `FrameLayout` and stands its own protocol up with
the same shape. It exercises the **generator**, not the integration, and it is a stand-in that can drift
— the compilation tests are what run against the real protocol.

**Nothing here imports `FrameLayout` except the tests.** The plugin manipulates syntax and the
declarations name it by string, and `@FLLayoutIdentifiable` is `@attached(member)`, which names no
protocol. `FrameLayout` is declared as a dependency anyway, for two reasons: the compilation tests need
it, and it stops the resolver pairing a macro release with a core too old for what it generates.

## Two destinations, and each covers half

```sh
make test              # both
make test-expansion    # swift test, macOS — the snapshots
make test-compilation  # xcodebuild, iOS — type-checks an expansion
make run-background    # the scratch target
```

The iOS run uses the `FrameLayoutMacros-Package` scheme, not `FrameLayoutMacros`. SwiftPM generates
schemes from the target list, and adding `Background` moved the test action off the product scheme —
adding a target can re-shuffle them, so check `xcodebuild -list` if the test action goes missing.

The split is forced. The plugin is a host tool, so the snapshots only build for macOS; `FrameLayout` is
UIKit-only, so anything importing it only builds for iOS. Target dependencies are conditioned on
platform and each test file is guarded, which is why `swift test` and the iOS run report different
counts rather than one being broken.

**Snapshots cannot catch drift.** They compare emitted text against stored text, and both drift
together: rename `hashLayoutIdentity` in `FrameLayout` and every snapshot still matches while every
consumer breaks. `make test-compilation` is the one with teeth. There is no CI and no cross-repo
trigger — deliberately, until the two repos are changing together often enough to hurt.

## What the generator emits

`field.isLayoutEquivalent(to: other.field)` and `field.hashLayoutIdentity(into: &hasher)` for every
stored property not marked `@FLLayoutNeutral`. **Not `==`**, which would flatten any stored type that
narrows internally.

The cost is that every stored type must conform to `FLLayoutEquatable`. `FrameLayout` conforms the
standard ones; anything else is a compile error at the property that stores it, fixed by a one-line
conformance. That is the intended ergonomics, not a gap.

Marking is a **denylist**: forgetting a mark costs a missed merge, marking something that does affect
layout is a wrong hit and nothing checks it.

Structs only. An enum's data lives in associated values, which have no attribute position, so the mark
could not be written there even with a generator that walked cases — and without marking there is
nothing to generate but `==`.

## Rules

`.claude/rules/` carries the generic half of `FrameLayout`'s rule set — commit messages, rationale
placement, Swift conventions, value expressions, precedence. They are **copies**, and their examples
name `FL*` types that do not exist here; read those as illustrations. The architecture rules stayed
behind, being about nodes and layout.
