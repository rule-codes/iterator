extension Iterator {

    public struct Buffered<Base: Iterator.`Protocol` & ~Copyable & ~Escapable, Element: ~Copyable, Failure: Swift::Error>: Iterator.`Protocol`, ~Copyable, ~Escapable
    where Base.Element == Element, Base.Failure == Failure {
        private var base: Base
        private var pending: Node?

        private final class Node {
            var element: Element?
            let next: Node?
            init(_ element: consuming Element, next: Node?) {
                self.element = .some(consume element)
                self.next = next
            }
        }

        @_lifetime(copy base)
        public init(_ base: consuming Base) {
            self.base = base
            self.pending = nil
        }

        public mutating func next() throws(Failure) -> Element? {
            if let node = pending {
                pending = node.next
                var result: Element? = nil
                swap(&result, &node.element)
                return result
            }
            return try base.next()
        }

        public mutating func unread(_ element: consuming Element) {
            pending = Node(element, next: pending)
        }
    }
}

extension Iterator::Iterator.Buffered: Escapable
where Base: ~Copyable & Escapable, Element: ~Copyable {}

extension Iterator::Iterator.Buffered where Failure == Never {

    public init<Source: Swift::Sequence>(_ source: consuming Source)
    where Base == Iterator::Iterator.Standard<Source.Iterator> {
        self.init(Iterator::Iterator.Standard(source.makeIterator()))
    }
}

// An initializer of `Iterator.Buffered` that pins `Base` to `Iterator.Flattened<Source.Iterator>` aborts every
// compiler built with assertions, Windows' among them (rule-codes/toolchain-issues#44), so an `Iterable` makes
// its buffer itself.
extension Iterable where Self: ~Copyable & ~Escapable, Iterator.Element: Copyable & Escapable {

    @_lifetime(borrow self)
    public func buffered() -> Iterator::Iterator.Buffered<
        Iterator::Iterator.Flattened<Self.Iterator>, Self.Iterator.Element, Self.Iterator.Failure
    > {
        Iterator::Iterator.Buffered(Iterator::Iterator.Flattened(makeIterator()))
    }
}
