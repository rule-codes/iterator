# iterator

Use this package to write or drive an iterator whose elements, iterator or source may be ~Copyable or ~Escapable, with typed failures.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/iterator", branch: "main")`
- `.product(name: "Iterator", package: "iterator")`

## Products

- `Iterator` (library)

## Traits

- `Empty`
- `Single`
- `Search`
- `Repetition`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Iterator

- `Empty.Failure` (typealias)
- `Iterable` (protocol)
- `Iterator` (enum)
- `Iterator.Async` (enum)
- `Iterator.Async.Protocol` (protocol)
- `Iterator.Buffered` (struct)
- `Iterator.Chunk` (struct)
- `Iterator.Chunk.Failure` (typealias)
- `Iterator.Chunk.Protocol` (typealias)
- `Iterator.Flattened` (struct)
- `Iterator.Materializing` (struct)
- `Iterator.Once` (enum)
- `Iterator.Once.Failure` (typealias)
- `Iterator.Protocol` (protocol)
- `Iterator.Standard` (struct)
- `Iterator.Witness` (struct)
- `Single.Iterator` (struct)
- `Single.Iterator.Failure` (typealias)
