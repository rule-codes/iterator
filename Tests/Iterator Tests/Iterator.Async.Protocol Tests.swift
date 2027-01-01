import Iterator
import Standard_Library_Extensions_Test_Support
import Testing

@Suite struct `Iterator.Async.Protocol Tests` {}

extension `Iterator.Async.Protocol Tests` {

    struct Token: ~Copyable {
        let value: Int
    }

    final class Plain {
        var value: Int
        init(_ value: Int) { self.value = value }
    }

    struct Cut: Swift.Error, Equatable {}

    struct Tokens: ~Copyable, Iterator.Async.`Protocol` {
        var left: Int

        mutating func next() async -> sending Token? {
            guard left > 0 else { return nil }
            left -= 1
            return Token(value: left)
        }
    }

    struct Plains: ~Copyable, Iterator.Async.`Protocol` {
        var left: Int

        mutating func next() async throws(Cut) -> sending Plain? {
            guard left > 0 else { throw Cut() }
            left -= 1
            return Plain(left)
        }
    }

    static func sum<Source: Iterator.Async.`Protocol` & ~Copyable>(_ source: inout Source) async throws(Source.Failure) -> Int
    where Source.Element == Plain {
        var total = 0
        while let plain = try await source.next() {
            total += await Task {
                plain.value += 1
                return plain.value
            }.value
        }
        return total
    }
}

extension `Iterator.Async.Protocol Tests` {

    @Test(.hang) func `elements that cannot be copied arrive in order, and the end stays`() async {
        var tokens = Tokens(left: 2)
        let first = await tokens.next()?.value
        let second = await tokens.next()?.value
        let end = await tokens.next() == nil
        let again = await tokens.next() == nil
        #expect(first == 1)
        #expect(second == 0)
        #expect(end)
        #expect(again)
    }

    @Test(.hang) func `a value that is not Sendable goes to another task, and a cut is an error of its own type`() async {
        var plains = Plains(left: 3)
        await #expect(throws: Cut.self) { _ = try await Self.sum(&plains) }
    }
}
