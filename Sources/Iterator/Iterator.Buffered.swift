extension Iterator {

    public struct Buffered<Base: Iterator.`Protocol` & ~Copyable & ~Escapable, Element: ~Copyable, Failure: Swift::Error>: Iterator.`Protocol`, ~Copyable, ~Escapable
    where Base.Element == Element, Base.Failure == Failure {
        @usableFromInline var base: Base
        @usableFromInline var pending: Node?

        @inlinable
        @_lifetime(copy base)
        public init(_ base: consuming Base) {
            self.base = base
            self.pending = nil
        }
    }
}

extension Iterator::Iterator.Buffered: Escapable
where Base: ~Copyable & Escapable, Element: ~Copyable {}

extension Iterator::Iterator.Buffered where Failure == Never {

    @inlinable
    public init<Source: Swift::Sequence>(_ source: consuming Source)
    where Base == Iterator::Iterator.Standard<Source.Iterator> {
        self.init(Iterator::Iterator.Standard(source.makeIterator()))
    }
}

extension Iterable where Self: ~Copyable & ~Escapable, Iterator.Element: Copyable & Escapable {

    @inlinable
    @_lifetime(borrow self)
    public func buffered()
        -> Iterator::Iterator.Buffered<
            Iterator::Iterator.Flattened<Self.Iterator>, Self.Iterator.Element, Self.Iterator.Failure
        >
    {
        Iterator::Iterator.Buffered(Iterator::Iterator.Flattened(makeIterator()))
    }
}

extension Iterator.Buffered where Base: ~Copyable & ~Escapable, Element: ~Copyable {

    @inlinable
    public mutating func next() throws(Failure) -> Element? {
        if let node = pending {
            pending = node.next
            var result: Element? = nil
            swap(&result, &node.element)
            return result
        }
        return try base.next()
    }

    @inlinable
    public mutating func unread(_ element: consuming Element) {
        pending = Node(element, next: pending)
    }
}
