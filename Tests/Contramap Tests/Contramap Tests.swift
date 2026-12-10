import Contramap
import Contramap_Test_Support
import Testing

enum `Contramap Tests` {}

extension `Contramap Tests` {
    @Suite struct `Borrowed input adaptation` {
        private struct Owned: ~Copyable { let value: Int }
        private enum Failure: Swift.Error, Equatable { case rejected }

        @Test func `projection borrows its owner and produces a noncopyable result`() {
            let projection = Contramap { (source: borrowing Owned) in Owned(value: source.value + 1) }
            let source = Owned(value: 2)
            let first = projection(source)
            let second = projection(source)
            #expect(first.value == 3)
            #expect(second.value == 3)
            #expect(source.value == 2)
        }

        @Test func `projection accepts scoped input`() {
            let projection = Contramap { (source: borrowing Span<Int>) in source.count }
            let values = [1, 2]
            let result = projection(values.span)
            #expect(result == 2)
        }

        @Test func `projection preserves typed failures`() {
            let projection = Contramap { (source: borrowing Int) throws(Failure) -> Int in
                guard source > 0 else { throw .rejected }
                return copy source
            }
            #expect(throws: Failure.rejected) { try projection(0) }
        }
    }
}

extension `Contramap Tests` {
    @Suite struct Laws {
        private struct Owned: ~Copyable { let value: Int }
        private enum Failure: Swift.Error, Equatable { case rejected }

        private static func checked(_ source: borrowing Int) throws(Failure) -> Int {
            guard source > 0 else { throw .rejected }
            return source * 2
        }

        @Test func `every call runs the projection again`() {
            let owned = Contramap<Owned, Owned, Never>.Laws.recomputation(
                { (source: borrowing Owned) in Owned(value: source.value) },
                on: Owned(value: 1)
            )
            #expect(owned)
            let values = [1, 2, 3]
            let scoped = Contramap<Span<Int>, Int, Never>.Laws.recomputation(
                { (source: borrowing Span<Int>) in source.count },
                on: values.span
            )
            #expect(scoped)
            let succeeding = Contramap<Int, Int, Failure>.Laws.recomputation(Self.checked, on: 1)
            #expect(succeeding)
            let failing = Contramap<Int, Int, Failure>.Laws.recomputation(Self.checked, on: 0)
            #expect(failing)
        }

        @Test func `a call returns what the projection returns`() {
            let succeeding = Contramap<Int, Int, Failure>.Laws.agreement(Self.checked, on: 4)
            #expect(succeeding)
            let failing = Contramap<Int, Int, Failure>.Laws.agreement(Self.checked, on: -1)
            #expect(failing)
            let values = [5, 6]
            let scoped = Contramap<Span<Int>, Int, Never>.Laws.agreement(
                { (source: borrowing Span<Int>) in source[0] },
                on: values.span
            )
            #expect(scoped)
        }
    }
}
