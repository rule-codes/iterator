extension Iterator {
    public struct Standard<Wrapped: Swift::IteratorProtocol>: Iterator.`Protocol` {
        public var wrapped: Wrapped
        @inlinable
        public init(_ wrapped: Wrapped) { self.wrapped = wrapped }
    }
}

extension Iterator.Standard {
    @inlinable
    public mutating func next() -> Wrapped.Element? { wrapped.next() }
}
