#if Single
    public import Single
    public import Cardinal
    public import Carrier

    extension Single: Iterable where Element: Copyable {

        @inlinable
        public borrowing func makeIterator() -> Iterator {
            Iterator(element)
        }
    }

    extension Single where Element: Copyable {
        public struct Iterator: __IteratorChunkProtocol {
            @usableFromInline var storage: Swift::InlineArray<1, Element>
            @usableFromInline var done: Bool

            @inlinable
            public init(_ element: Element) {
                self.storage = Swift::InlineArray(repeating: element)
                self.done = false
            }
        }
    }

    extension Single.Iterator {
        public typealias Failure = Never

        @inlinable
        @_lifetime(&self)
        public mutating func next(
            maximumCount: some Carrier.`Protocol`<Cardinal>
        ) -> Swift::Span<Element> {
            let take = done || maximumCount.underlying == .zero ? 0 : 1
            if take == 1 { done = true }
            return storage.span.extracting(first: take)
        }
    }
#endif
