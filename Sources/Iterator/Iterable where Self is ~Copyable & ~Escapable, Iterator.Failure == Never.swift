public import Cardinal

extension Iterable where Self: ~Copyable & ~Escapable, Iterator.Failure == Never {

    @inlinable
    public borrowing func allSatisfy<E: Swift::Error>(
        _ predicate: (borrowing Iterator.Element) throws(E) -> Bool
    ) throws(E) -> Bool {
        try !contains(where: { (element: borrowing Iterator.Element) throws(E) -> Bool in
            try !predicate(element)
        })
    }

    @inlinable
    public borrowing func contains<E: Swift::Error>(
        where predicate: (borrowing Iterator.Element) throws(E) -> Bool
    ) throws(E) -> Bool {
        var iterator = makeIterator()
        while true {
            let span = iterator.next(maximumCount: Cardinal(UInt.max))
            if span.isEmpty { break }
            for i in span.indices {
                if try predicate(span[i]) { return true }
            }
        }
        return false
    }

    @inlinable
    public borrowing func forEach<E: Swift::Error>(
        _ body: (borrowing Iterator.Element) throws(E) -> Void
    ) throws(E) {
        var iterator = makeIterator()
        while true {
            let span = iterator.next(maximumCount: Cardinal(UInt.max))
            if span.isEmpty { break }
            for i in span.indices {
                try body(span[i])
            }
        }
    }

    @inlinable
    public borrowing func reduce<Result: ~Copyable, E: Swift::Error>(
        into initial: consuming Result,
        _ accumulate: (inout Result, borrowing Iterator.Element) throws(E) -> Void
    ) throws(E) -> Result {
        var result = initial
        var iterator = makeIterator()
        while true {
            let span = iterator.next(maximumCount: Cardinal(UInt.max))
            if span.isEmpty { break }
            for i in span.indices {
                try accumulate(&result, span[i])
            }
        }
        return result
    }
}
