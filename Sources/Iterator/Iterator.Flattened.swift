extension Iterator {
    public struct Flattened<Source: __IteratorChunkProtocol & ~Copyable & ~Escapable>: Iterator.`Protocol`, ~Copyable, ~Escapable
    where Source.Element: Copyable & Escapable {
        @usableFromInline var source: Source
        @inlinable
        @_lifetime(copy source)
        public init(_ source: consuming Source) { self.source = source }
    }
}

extension Iterator.Flattened where Source: ~Copyable & ~Escapable {
    @inlinable
    public mutating func next() throws(Source.Failure) -> Source.Element? {
        try source.next()
    }
}
