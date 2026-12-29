# contramap

Use this package when you need to read a value out of a source you only borrow, such as a noncopyable owner or a scoped Span, so the caller keeps the source and can project from it again.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/contramap", branch: "main")`
- `.product(name: "Contramap", package: "contramap")`
- `.product(name: "Contramap Test Support", package: "contramap")`

## Products

- `Contramap` (library)
- `Contramap Test Support` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Contramap

- `Contramap` (struct)

### Contramap_Test_Support

- `Contramap.Laws` (enum)

## Laws

- `Contramap.Laws.agreement(_:on:)`
- `Contramap.Laws.recomputation(_:on:)`
