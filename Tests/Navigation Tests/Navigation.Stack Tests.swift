import Navigation
import Testing

enum `Navigation.Stack Tests` {}

extension `Navigation.Stack Tests` {
    @Suite struct `Navigation stacks preserve ordered placements with unique identities` {

        enum Screen: Sendable, Hashable {
            case list
            case detail(Int)
            case edit
        }

        struct Placer {
            var source = Navigation.Source()

            mutating func callAsFunction(_ screen: Screen) -> Navigation.Destination<Screen> {
                Navigation.Destination(identity: source.mint(), value: screen)
            }
        }
    }
}

extension `Navigation.Stack Tests`.`Navigation stacks preserve ordered placements with unique identities` {
    @Suite struct `Navigation stack operations preserve placement order and structural equality` {}

    @Suite struct `Navigation stack failures preserve state and reject duplicate or absent identities` {}

    @Suite struct `No navigation stack integration cases are defined` {}
}

extension `Navigation.Stack Tests`.`Navigation stacks preserve ordered placements with unique identities`.`Navigation stack operations preserve placement order and structural equality` {
    typealias Screen = `Navigation.Stack Tests`.`Navigation stacks preserve ordered placements with unique identities`.Screen
    typealias Placer = `Navigation.Stack Tests`.`Navigation stacks preserve ordered placements with unique identities`.Placer

    @Test func `a new stack holds nothing`() {
        let stack = Navigation.Stack<Screen>()

        #expect(stack.isEmpty)
        #expect(stack.count == 0)
        #expect(stack.top == nil)
    }

    @Test func `push adds above the previous top`() throws {
        var place = Placer()
        var stack = Navigation.Stack<Screen>()

        try stack.push(place(.list))
        try stack.push(place(.detail(7)))

        #expect(stack.count == 2)
        #expect(stack.top?.value == .detail(7))
        #expect(stack.first?.value == .list)
    }

    @Test func `pop removes and returns the top`() throws {
        var place = Placer()
        var stack = Navigation.Stack<Screen>()
        try stack.push(place(.list))
        let detail = place(.detail(7))
        try stack.push(detail)

        let popped = stack.pop()

        #expect(popped == detail)
        #expect(stack.count == 1)
        #expect(stack.top?.value == .list)
    }

    @Test func `pop to an earlier placement discards everything above it`() throws {
        var place = Placer()
        var stack = Navigation.Stack<Screen>()
        let list = place(.list)
        try stack.push(list)
        try stack.push(place(.detail(1)))
        try stack.push(place(.edit))

        try stack.pop(to: list.identity)

        #expect(stack.count == 1)
        #expect(stack.top == list)
    }

    @Test func `pop to the current top removes nothing`() throws {
        var place = Placer()
        var stack = Navigation.Stack<Screen>()
        try stack.push(place(.list))
        let edit = place(.edit)
        try stack.push(edit)

        try stack.pop(to: edit.identity)

        #expect(stack.count == 2)
        #expect(stack.top == edit)
    }

    @Test func `contains and destination find a placement by identity`() throws {
        var place = Placer()
        var stack = Navigation.Stack<Screen>()
        let detail = place(.detail(3))
        try stack.push(place(.list))
        try stack.push(detail)

        #expect(stack.contains(detail.identity))
        #expect(stack.destination(detail.identity) == detail)
    }

    @Test func `the sequence initializer preserves bottom-to-top order`() throws {
        var place = Placer()
        let placements = [place(.list), place(.detail(2)), place(.edit)]

        let stack = try Navigation.Stack(placements)

        #expect(Array(stack) == placements)
        #expect(stack.top?.value == .edit)
    }

    @Test func `the same destination visited twice yields two placements`() throws {
        var place = Placer()
        var stack = Navigation.Stack<Screen>()
        let first = place(.detail(9))
        let second = place(.detail(9))
        try stack.push(first)
        try stack.push(second)

        #expect(first.value == second.value)
        #expect(stack.count == 2)

        try stack.pop(to: first.identity)
        #expect(stack.count == 1)
        #expect(stack.top == first)
    }

    @Test func `stacks are values with structural equality`() throws {
        var place = Placer()
        let placements = [place(.list), place(.edit)]
        let left = try Navigation.Stack(placements)
        var right = try Navigation.Stack(placements)

        #expect(left == right)

        _ = right.pop()
        #expect(left != right)
        #expect(left.count == 2)
    }
}

extension `Navigation.Stack Tests`.`Navigation stacks preserve ordered placements with unique identities`.`Navigation stack failures preserve state and reject duplicate or absent identities` {
    typealias Screen = `Navigation.Stack Tests`.`Navigation stacks preserve ordered placements with unique identities`.Screen
    typealias Placer = `Navigation.Stack Tests`.`Navigation stacks preserve ordered placements with unique identities`.Placer

    @Test func `popping an empty stack returns nothing`() {
        var stack = Navigation.Stack<Screen>()

        #expect(stack.pop() == nil)
        #expect(stack.isEmpty)
    }

    @Test func `pushing a duplicate identity throws and leaves the stack untouched`() throws {
        var place = Placer()
        var stack = Navigation.Stack<Screen>()
        let list = place(.list)
        try stack.push(list)
        let clash = Navigation.Destination(identity: list.identity, value: Screen.edit)

        #expect(throws: Navigation.Error.duplicate(list.identity)) {
            try stack.push(clash)
        }

        #expect(stack.count == 1)
        #expect(stack.top == list)
    }

    @Test func `popping to an absent identity throws and leaves the stack untouched`() throws {
        var place = Placer()
        var stack = Navigation.Stack<Screen>()
        try stack.push(place(.list))
        try stack.push(place(.edit))
        let absent = place(.detail(0)).identity

        #expect(throws: Navigation.Error.unknown(absent)) {
            try stack.pop(to: absent)
        }

        #expect(stack.count == 2)
    }

    @Test func `popping to an identity already popped throws`() throws {
        var place = Placer()
        var stack = Navigation.Stack<Screen>()
        try stack.push(place(.list))
        let edit = place(.edit)
        try stack.push(edit)
        _ = stack.pop()

        #expect(throws: Navigation.Error.unknown(edit.identity)) {
            try stack.pop(to: edit.identity)
        }
    }

    @Test func `the sequence initializer rejects duplicate identities`() {
        var place = Placer()
        let list = place(.list)
        let clash = Navigation.Destination(identity: list.identity, value: Screen.edit)

        #expect(throws: Navigation.Error.duplicate(list.identity)) {
            _ = try Navigation.Stack([list, clash])
        }
    }
}

private struct Seeded: Swift.RandomNumberGenerator {
    var state: UInt64

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var mixed = state
        mixed = (mixed ^ (mixed >> 30)) &* 0xBF58_476D_1CE4_E5B9
        mixed = (mixed ^ (mixed >> 27)) &* 0x94D0_49BB_1331_11EB
        return mixed ^ (mixed >> 31)
    }
}

extension `Navigation.Stack Tests`.`Navigation stacks preserve ordered placements with unique identities`.`Navigation stack operations preserve placement order and structural equality` {
    @Test func `modify changes the value in place and keeps the identity`() throws {
        var source = Navigation.Source(next: Navigation.Identity(10))
        var stack = Navigation.Stack<Screen>()
        let first = stack.push(.detail(5), from: &source)
        let second = stack.push(.detail(5), from: &source)

        let before = try stack.modify(first) { value in
            defer { value = .edit }
            return value
        }

        #expect(before == .detail(5))
        #expect(stack.map(\.value) == [.edit, .detail(5)])
        #expect(stack.map(\.identity) == [first, second])
    }

    @Test func `modify by position changes only that placement`() throws {
        var source = Navigation.Source()
        var stack = Navigation.Stack<Screen>()
        stack.push(.list, from: &source)
        stack.push(.list, from: &source)

        try stack.modify(at: 1) { $0 = .edit }

        #expect(stack.map(\.value) == [.list, .edit])
        #expect(stack.map(\.identity) == [Navigation.Identity(0), Navigation.Identity(1)])
    }

    @Test func `pop through removes the placement and all above it`() throws {
        var source = Navigation.Source()
        var stack = Navigation.Stack<Screen>()
        stack.push(.list, from: &source)
        let detail = stack.push(.detail(1), from: &source)
        let edit = stack.push(.edit, from: &source)

        let popped = try stack.pop(through: detail)

        #expect(popped.map(\.identity) == [detail, edit])
        #expect(stack.map(\.value) == [.list])
        #expect(try stack.pop(through: Navigation.Identity(0)).count == 1)
        #expect(stack.isEmpty)
    }

    @Test func `replace says which placements left, stayed and came`() throws {
        var place = Placer()
        let list = place(.list)
        let detail = place(.detail(1))
        let edit = place(.edit)
        var stack = try Navigation.Stack([list, detail])
        let changed = Navigation.Destination(identity: list.identity, value: Screen.detail(2))

        let change = try stack.replace([edit, changed])

        #expect(change == Navigation.Stack.Change(left: [detail], stayed: [changed], came: [edit]))
        #expect(Array(stack) == [edit, changed])

        let emptied = try stack.replace([])
        #expect(emptied == Navigation.Stack.Change(left: [edit, changed], stayed: [], came: []))
        #expect(stack.isEmpty)

        let filled = try stack.replace([list])
        #expect(filled == Navigation.Stack.Change(left: [], stayed: [], came: [list]))
    }

    @Test func `pushing a value takes identities from the source and skips those in use`() throws {
        var source = Navigation.Source(next: Navigation.Identity(7))
        var stack = try Navigation.Stack([
            Navigation.Destination(identity: Navigation.Identity(8), value: Screen.list)
        ])

        #expect(stack.push(.edit, from: &source) == Navigation.Identity(7))
        #expect(stack.push(.edit, from: &source) == Navigation.Identity(9))
        #expect(source.next == Navigation.Identity(10))
    }

    @Test(arguments: [UInt64(1), 2, 3, 4, 5])
    func `random runs agree with an array of pairs`(seed: UInt64) throws {
        var random = Seeded(state: seed)
        var source = Navigation.Source()
        var stack = Navigation.Stack<Screen>()
        var model: [(identity: Navigation.Identity, value: Screen)] = []

        for step in 0..<400 {
            let chosen = Int.random(in: 0..<8, using: &random)
            let position = model.isEmpty ? nil : Int.random(in: model.indices, using: &random)
            switch (chosen, position) {
            case (0...2, _):
                let identity = stack.push(.detail(step), from: &source)
                model.append((identity: identity, value: .detail(step)))

            case (3, let position?):
                try stack.modify(model[position].identity) { $0 = .detail(-step) }
                model[position].value = .detail(-step)

            case (4, let position?):
                try stack.modify(at: position) { $0 = .edit }
                model[position].value = .edit

            case (5, let position?):
                let popped = try stack.pop(through: model[position].identity)
                #expect(popped.map(\.identity) == model[position...].map(\.identity))
                model.removeSubrange(position...)

            case (6, _):
                let old = model.map(\.identity)
                var next = model.shuffled(using: &random)
                next.removeLast(next.count / 3)
                next.append((identity: source.mint(), value: .list))
                let change = try stack.replace(
                    next.map { Navigation.Destination(identity: $0.identity, value: $0.value) }
                )
                let new = next.map(\.identity)
                #expect(change.left.map(\.identity) == old.filter { !new.contains($0) })
                #expect(change.stayed.map(\.identity) == new.filter { old.contains($0) })
                #expect(change.came.map(\.identity) == new.filter { !old.contains($0) })
                model = next

            default:
                #expect(stack.pop()?.identity == model.popLast()?.identity)
            }
            #expect(stack.map(\.identity) == model.map(\.identity))
            #expect(stack.map(\.value) == model.map(\.value))
        }
    }
}

extension `Navigation.Stack Tests`.`Navigation stacks preserve ordered placements with unique identities`.`Navigation stack failures preserve state and reject duplicate or absent identities` {
    @Test func `modifying or popping through an unknown identity throws and changes nothing`() throws {
        var source = Navigation.Source()
        var stack = Navigation.Stack<Screen>()
        stack.push(.list, from: &source)
        let before = stack
        let absent = Navigation.Identity(99)

        #expect(throws: Navigation.Error.unknown(absent)) {
            try stack.modify(absent) { $0 = .edit }
        }
        #expect(throws: Navigation.Error.unknown(absent)) {
            try stack.pop(through: absent)
        }
        #expect(stack == before)
    }

    @Test func `an empty stack has no placement to modify or pop through`() {
        var stack = Navigation.Stack<Screen>()

        #expect(throws: Navigation.Error.vacant(0)) {
            try stack.modify(at: 0) { $0 = .edit }
        }
        #expect(throws: Navigation.Error.unknown(Navigation.Identity(0))) {
            try stack.pop(through: Navigation.Identity(0))
        }
    }

    @Test(arguments: [-1, 1])
    func `modifying a position outside the stack throws`(position: Int) throws {
        var source = Navigation.Source()
        var stack = Navigation.Stack<Screen>()
        stack.push(.list, from: &source)

        #expect(throws: Navigation.Error.vacant(position)) {
            try stack.modify(at: position) { $0 = .edit }
        }
        #expect(stack.map(\.value) == [.list])
    }

    @Test func `replacing with a duplicate identity throws and changes nothing`() throws {
        var place = Placer()
        let list = place(.list)
        var stack = try Navigation.Stack([list])

        #expect(throws: Navigation.Error.duplicate(list.identity)) {
            try stack.replace([list, list])
        }
        #expect(Array(stack) == [list])
    }
}
