import Cardinal
import Carrier
import Either
import Iterator
import Testing

private enum SourceError: Swift::Error { case boom }

private struct FailingChunk: ~Copyable, ~Escapable {
    @usableFromInline let span: Swift::Span<Int>
    @usableFromInline let failAt: Int
    @usableFromInline var position: Int

    @_lifetime(copy span)
    init(_ span: Swift::Span<Int>, failAt: Int) {
        self.span = span
        self.failAt = failAt
        self.position = 0
    }
}

extension FailingChunk: __IteratorChunkProtocol {
    typealias Element = Int
    typealias Failure = SourceError

    @_lifetime(&self)
    mutating func next(
        maximumCount: some Carrier.`Protocol`<Cardinal>
    ) throws(SourceError) -> Swift::Span<Int> {
        if position == failAt { throw .boom }
        guard position < span.count else { return span.extracting(first: 0) }
        let result = span.extracting(droppingFirst: position).extracting(first: 1)
        position += 1
        return result
    }
}

private struct FailingSource: Iterator::Iterable {
    let values: [Int]
    let failAt: Int
}

extension FailingSource {
    @_lifetime(borrow self)
    borrowing func makeIterator() -> FailingChunk {
        FailingChunk(values.span, failAt: failAt)
    }
}

enum `Iterable.ForEach.Fallible Tests` {}

extension `Iterable.ForEach.Fallible Tests` {
    @Suite struct `Fallible traversal distinguishes iterator failures from body failures` {
    }
}

extension `Iterable.ForEach.Fallible Tests`.`Fallible traversal distinguishes iterator failures from body failures` {
    @Suite struct `No fallible iterable traversal boundary cases are defined` {}

    @Suite struct `No fallible iterable traversal integration cases are defined` {}

    @Suite struct `Fallible iterable operations preserve the origin of each failure` {}
}

extension `Iterable.ForEach.Fallible Tests`.`Fallible traversal distinguishes iterator failures from body failures`.`Fallible iterable operations preserve the origin of each failure` {
    @Test
    func `an iterator failure surfaces as Either.right`() {
        let source = FailingSource(values: [10, 20, 30], failAt: 2)
        var seen: [Int] = []
        var isRight = false
        do throws(Either<Never, SourceError>) {
            try source.forEach { seen.append($0) }
        } catch {

            if case .right = error { isRight = true }
        }
        #expect(isRight)
        #expect(seen == [10, 20])
    }

    @Test
    func `a body error surfaces as Either.left`() {
        enum Stop: Swift::Error { case now }
        let source = FailingSource(values: [10, 20, 30], failAt: 99)
        var seen: [Int] = []
        var isLeft = false
        do throws(Either<Stop, SourceError>) {
            try source.forEach { element throws(Stop) in
                seen.append(element)
                if element == 20 { throw Stop.now }
            }
        } catch {

            if case .left = error { isLeft = true }
        }
        #expect(isLeft)
        #expect(seen == [10, 20])
    }

    @Test
    func `fallible contains surfaces an iterator failure as Either.right`() {
        let source = FailingSource(values: [10, 20, 30], failAt: 1)
        var isRight = false
        do throws(Either<Never, SourceError>) {
            _ = try source.contains { $0 == 99 }
        } catch {
            if case .right = error { isRight = true }
        }
        #expect(isRight)
    }

    @Test
    func `fallible first(where:) returns a match before the iterator fails, else its failure`() throws {
        let source = FailingSource(values: [10, 20, 30], failAt: 2)
        #expect(try source.first { $0 == 20 } == 20)
        #expect(try FailingSource(values: [10], failAt: 99).first { $0 == 99 } == nil)
        var isRight = false
        do throws(Either<Never, SourceError>) {
            _ = try source.first { $0 == 30 }
        } catch {
            if case .right = error { isRight = true }
        }
        #expect(isRight)
    }

    @Test
    func `fallible first(where:) surfaces a predicate error as Either.left`() {
        enum Stop: Swift::Error { case now }
        let source = FailingSource(values: [10, 20, 30], failAt: 99)
        var isLeft = false
        do throws(Either<Stop, SourceError>) {
            _ = try source.first { (element: Int) throws(Stop) -> Bool in
                if element == 20 { throw Stop.now }
                return false
            }
        } catch {
            if case .left = error { isLeft = true }
        }
        #expect(isLeft)
    }

    @Test
    func `fallible reduce surfaces a closure error as Either.left`() {
        enum Stop: Swift::Error { case now }
        let source = FailingSource(values: [10, 20, 30], failAt: 99)
        var isLeft = false
        do throws(Either<Stop, SourceError>) {
            _ = try source.reduce(into: 0) { (accumulator: inout Int, element: Int) throws(Stop) in
                if element == 20 { throw Stop.now }
                accumulator += element
            }
        } catch {
            if case .left = error { isLeft = true }
        }
        #expect(isLeft)
    }

    @Test
    func `a source that does not fail answers for all its elements`() throws {
        let source = FailingSource(values: [10, 20, 30], failAt: 99)
        #expect(try source.contains { $0 == 30 })
        #expect(try !source.contains { $0 == 40 })
        #expect(try source.reduce(into: 0) { $0 += $1 } == 60)
        var seen: [Int] = []
        try source.forEach { seen.append($0) }
        #expect(seen == [10, 20, 30])
    }

    @Test
    func `fallible contains surfaces a predicate error as Either.left`() {
        enum Stop: Swift::Error, Equatable { case now }
        let source = FailingSource(values: [10, 20, 30], failAt: 99)
        #expect(throws: Either<Stop, SourceError>.left(.now)) {
            _ = try source.contains { (element: Int) throws(Stop) -> Bool in
                if element == 20 { throw Stop.now }
                return false
            }
        }
    }

    @Test
    func `fallible reduce surfaces an iterator failure as Either.right`() {
        let source = FailingSource(values: [10, 20, 30], failAt: 2)
        #expect(throws: Either<Never, SourceError>.right(.boom)) {
            _ = try source.reduce(into: 0) { $0 += $1 }
        }
    }
}
