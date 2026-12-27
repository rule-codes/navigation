import Navigation
import Testing

enum `Navigation.Identity Tests` {}

extension `Navigation.Identity Tests` {
    @Suite struct `Navigation identities preserve ordinal minting and source value semantics` {
    }
}

extension `Navigation.Identity Tests`.`Navigation identities preserve ordinal minting and source value semantics` {
    @Suite struct `Identity sources mint ordered distinct values and reproduce recorded placements` {}

    @Suite struct `Restored and independent identity sources preserve ordinal comparison` {}

    @Suite struct `No navigation identity integration cases are defined` {}
}

extension `Navigation.Identity Tests`.`Navigation identities preserve ordinal minting and source value semantics`.`Identity sources mint ordered distinct values and reproduce recorded placements` {
    @Test func `a fresh source mints from zero`() throws {
        var source = Navigation.Source()

        #expect(try source.mint().underlying == 0)
        #expect(try source.mint().underlying == 1)
        #expect(try source.mint().underlying == 2)
    }

    @Test func `next reports the identity mint will return`() throws {
        var source = Navigation.Source()
        _ = try source.mint()

        let announced = source.next
        let minted = try source.mint()

        #expect(announced == minted)
    }

    @Test func `minted identities are never equal to one another`() throws {
        var source = Navigation.Source()
        var seen: Set<Navigation.Identity> = []

        for _ in 0..<128 {
            let minted = try source.mint()
            #expect(!seen.contains(minted))
            seen.insert(minted)
        }

        #expect(seen.count == 128)
    }

    @Test func `comparison reports mint order`() throws {
        var source = Navigation.Source()
        let earlier = try source.mint()
        let later = try source.mint()

        #expect(earlier < later)
        #expect(!(later < earlier))
        #expect(earlier != later)
    }

    @Test func `a source is a value, so copies mint independently`() throws {
        var original = Navigation.Source()
        _ = try original.mint()

        var copy = original
        let fromCopy = try copy.mint()
        let fromOriginal = try original.mint()

        #expect(fromCopy == fromOriginal)
        #expect(copy == original)
    }

    @Test func `replaying the same placements reproduces the same identities`() throws {
        func run() throws -> [Navigation.Identity] {
            var source = Navigation.Source()
            return try (0..<8).map { _ in try source.mint() }
        }

        #expect(try run() == run())
    }
}

extension `Navigation.Identity Tests`.`Navigation identities preserve ordinal minting and source value semantics`.`Restored and independent identity sources preserve ordinal comparison` {
    @Test func `a restored source resumes from the recorded ordinal`() throws {
        var source = Navigation.Source(next: Navigation.Identity(41))

        #expect(try source.mint().underlying == 41)
        #expect(source.next.underlying == 42)
    }

    @Test func `identities minted by different sources compare by ordinal alone`() throws {
        var left = Navigation.Source()
        var right = Navigation.Source()

        #expect(try left.mint() == right.mint())
    }

    @Test func `a source whose identities have run out throws and stays as it is`() throws {
        var source = Navigation.Source(next: Navigation.Identity(.max - 1))
        #expect(try source.mint() == Navigation.Identity(.max - 1))

        let spent = source
        #expect(throws: Navigation.Error.exhausted) { try source.mint() }
        #expect(throws: Navigation.Error.exhausted) { try source.mint() }
        #expect(source == spent)
    }
}
