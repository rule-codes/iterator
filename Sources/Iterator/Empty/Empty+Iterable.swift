#if Empty
    public import Empty
    public import Cardinal
    public import Carrier

    extension Empty: Iterable where Element: ~Copyable {

        @inlinable
        public borrowing func makeIterator() -> Iterator {
            Iterator()
        }
    }

    extension Empty where Element: ~Copyable {
        public struct Iterator: __IteratorChunkProtocol {
            @inlinable
            public init() {}
        }
    }

    extension Empty.Iterator where Element: ~Copyable {
        public typealias Failure = Never

        @inlinable
        @_lifetime(&self)
        public mutating func next(
            maximumCount: some Carrier.`Protocol`<Cardinal>
        ) -> Swift::Span<Element> {
            Swift::Span<Element>()
        }
    }

    extension Empty.Iterator: Swift.Sendable where Element: ~Copyable {}
    extension Empty.Iterator: Swift.Equatable where Element: ~Copyable {}
    extension Empty.Iterator: Swift.Hashable where Element: ~Copyable {}
#endif
