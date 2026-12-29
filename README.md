# bitset

Use this package when you need a set of small nonnegative integers (indices, ids, positions) stored densely as one bit per possible member, so memory grows with the largest member, not with how many members there are.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/bitset", branch: "main")`
- `.product(name: "Bitset", package: "bitset")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Bitset` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Bitset

- `Bitset` (struct)
- `Bitset.Algebra` (struct)
- `Bitset.Algebra.Symmetric` (struct)
- `Bitset.Builder` (enum)
- `Bitset.Error` (enum)
- `Bitset.Error.Bounds` (struct)
- `Bitset.Error.Capacity` (struct)
- `Bitset.Fixed` (struct)
- `Bitset.Fixed.Algebra` (struct)
- `Bitset.Fixed.Algebra.Symmetric` (struct)
- `Bitset.Fixed.Error` (enum)
- `Bitset.Fixed.Error.Bounds` (struct)
- `Bitset.Fixed.Error.Capacity` (struct)
- `Bitset.Fixed.Error.Overflow` (struct)
- `Bitset.Fixed.Relation` (struct)
- `Bitset.Iterator` (struct)
- `Bitset.Relation` (struct)
- `Bitset.Static` (struct)
- `Bitset.Static.Algebra` (struct)
- `Bitset.Static.Algebra.Symmetric` (struct)
- `Bitset.Static.Error` (enum)
- `Bitset.Static.Error.Bounds` (struct)
- `Bitset.Static.Error.Overflow` (struct)
- `Bitset.Static.Relation` (struct)
