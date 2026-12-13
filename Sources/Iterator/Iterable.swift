public import Cardinal
public import Either

public protocol Iterable: ~Copyable, ~Escapable {

    associatedtype Iterator: __IteratorChunkProtocol, ~Copyable, ~Escapable
    where Iterator.Element: ~Copyable

    @_lifetime(borrow self)
    borrowing func makeIterator() -> Iterator
}

extension Iterable where Self: ~Copyable & ~Escapable {

    @inlinable
    public borrowing func contains<E: Swift::Error>(
        where predicate: (borrowing Iterator.Element) throws(E) -> Bool
    ) throws(Either<E, Iterator.Failure>) -> Bool {
        var iterator = makeIterator()
        while true {
            let span: Swift::Span<Iterator.Element>
            do throws(Iterator.Failure) {
                span = try iterator.next(maximumCount: Cardinal(UInt.max))
            } catch { throw Either.right(error) }
            if span.isEmpty { return false }
            for i in span.indices {
                do throws(E) {
                    if try predicate(span[i]) { return true }
                } catch {
                    throw Either.left(error)
                }
            }
        }
    }

    @inlinable
    public borrowing func forEach<E: Swift::Error>(
        _ body: (borrowing Iterator.Element) throws(E) -> Void
    ) throws(Either<E, Iterator.Failure>) {
        var iterator = makeIterator()
        while true {
            let span: Swift::Span<Iterator.Element>
            do throws(Iterator.Failure) {
                span = try iterator.next(maximumCount: Cardinal(UInt.max))
            } catch {
                throw Either.right(error)
            }
            if span.isEmpty { return }
            for i in span.indices {
                do throws(E) {
                    try body(span[i])
                } catch {
                    throw Either.left(error)
                }
            }
        }
    }

    @inlinable
    public borrowing func reduce<Result: ~Copyable, E: Swift::Error>(
        into initial: consuming Result,
        _ accumulate: (inout Result, borrowing Iterator.Element) throws(E) -> Void
    ) throws(Either<E, Iterator.Failure>) -> Result {
        var result = initial
        var iterator = makeIterator()
        while true {
            let span: Swift::Span<Iterator.Element>
            do throws(Iterator.Failure) {
                span = try iterator.next(maximumCount: Cardinal(UInt.max))
            } catch { throw Either.right(error) }
            if span.isEmpty { return result }
            for i in span.indices {
                do throws(E) {
                    try accumulate(&result, span[i])
                } catch {
                    throw Either.left(error)
                }
            }
        }
    }
}
