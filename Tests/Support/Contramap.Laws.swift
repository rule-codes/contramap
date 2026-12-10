public import Contramap

extension Contramap where Source: ~Copyable & ~Escapable, Target: ~Copyable {

    @frozen
    public enum Laws {}
}

extension Contramap.Laws where Source: ~Copyable & ~Escapable, Target: ~Copyable {

    @inlinable
    public static func recomputation(
        _ project: @escaping (borrowing Source) throws(Failure) -> Target,
        on source: borrowing Source
    ) -> Bool {
        var calls = 0
        let contramap = Contramap<Source, Target, Failure> { (source: borrowing Source) throws(Failure) -> Target in
            calls += 1
            return try project(source)
        }
        for _ in 0..<2 {
            do throws(Failure) {
                _ = try contramap(source)
            } catch {}
        }
        return calls == 2
    }
}

extension Contramap.Laws where Source: ~Copyable & ~Escapable, Target: Equatable, Failure: Equatable {

    @inlinable
    public static func agreement(
        _ project: @escaping (borrowing Source) throws(Failure) -> Target,
        on source: borrowing Source
    ) -> Bool {
        let contramap = Contramap<Source, Target, Failure>(project)
        do throws(Failure) {
            let projected = try contramap(source)
            do throws(Failure) {
                return try project(source) == projected
            } catch {
                return false
            }
        } catch {
            let failure = error
            do throws(Failure) {
                _ = try project(source)
                return false
            } catch {
                return error == failure
            }
        }
    }
}
