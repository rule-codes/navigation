#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Navigation
    import Testing

    extension Allocations {
        static let first = Navigation.Destination(identity: Navigation.Identity(1), value: 1)
        static let second = Navigation.Destination(identity: Navigation.Identity(2), value: 2)
        static let held: Navigation.Stack<Int> = {
            var stack = Navigation.Stack<Int>()
            do { try stack.push(Self.first) } catch {}
            return stack
        }()

        @Test
        func `Navigation.Destination.init(identity:value:)`() {
            Self.record("Navigation.Destination.init(identity:value:)", expected: 0) {
                Benchmark.consume(Navigation.Destination(identity: Navigation.Identity(3), value: 3))
            }
        }

        @Test
        func `Navigation.Source.init(next:)`() {
            Self.record("Navigation.Source.init(next:)", expected: 0) {
                Benchmark.consume(Navigation.Source(next: Navigation.Identity(3)))
            }
        }

        @Test
        func `Navigation.Stack.init(_:)`() {
            Self.record("Navigation.Stack.init(_:)", expected: 1) {
                do { Benchmark.consume(try Navigation.Stack(CollectionOfOne(Self.first))) } catch {}
            }
        }

        @Test
        func `Navigation.Stack.contains(_:)`() {
            Self.record("Navigation.Stack.contains(_:)", expected: 0) {
                Benchmark.consume(Self.held.contains(Navigation.Identity(1)))
            }
        }

        @Test
        func `Navigation.Stack.destination(_:)`() {
            Self.record("Navigation.Stack.destination(_:)", expected: 0) {
                Benchmark.consume(Self.held.destination(Navigation.Identity(1)))
            }
        }

        @Test
        func `Navigation.Stack.subscript(_:)`() {
            Self.record("Navigation.Stack.subscript(_:)", expected: 0) {
                Benchmark.consume(Self.held[Self.held.startIndex])
            }
        }

        @Test
        func `Navigation.Stack.push(_:)`() {
            var stack = Navigation.Stack<Int>()
            do { try stack.push(Self.first) } catch {}
            _ = stack.pop()
            Self.record("Navigation.Stack.push(_:)", expected: 0) {
                do { try stack.push(Self.first) } catch {}
                Benchmark.consume(stack.pop())
            }
        }

        @Test
        func `Navigation.Stack.push(_:from:)`() throws {
            var stack = Navigation.Stack<Int>()
            var source = Navigation.Source()
            try stack.push(1, from: &source)
            _ = stack.pop()
            Self.record("Navigation.Stack.push(_:from:)", expected: 0) {
                do { Benchmark.consume(try stack.push(2, from: &source)) } catch {}
                Benchmark.consume(stack.pop())
            }
        }

        @Test
        func `Navigation.Stack.pop(to:)`() {
            var stack = Navigation.Stack<Int>()
            do { try stack.push(Self.first) } catch {}
            do { try stack.push(Self.second) } catch {}
            _ = stack.pop()
            Self.record("Navigation.Stack.pop(to:)", expected: 0) {
                do { try stack.push(Self.second) } catch {}
                do { try stack.pop(to: Navigation.Identity(1)) } catch {}
                Benchmark.consume(stack.top)
            }
        }

        static let buttons: [Navigation.Dialog<Int, Int>.Button] = [
            Navigation.Dialog.Button(1, answer: 1), Navigation.Dialog.Button(2, role: .cancel),
        ]
        static let dialog: Navigation.Dialog<Int, Int>? = {
            do throws(Navigation.Error) {
                return try Navigation.Dialog(.alert, title: 0, buttons: Self.buttons)
            } catch {
                return nil
            }
        }()

        @Test
        func `Navigation.Dialog.init(_:title:message:buttons:)`() {
            Self.record("Navigation.Dialog.init(_:title:message:buttons:)", expected: 0) {
                do { Benchmark.consume(try Navigation.Dialog(.alert, title: 0, buttons: Self.buttons)) } catch {}
            }
        }

        static let next = CollectionOfOne(Self.second)

        @Test
        func `Navigation.Stack.replace(_:)`() {
            Self.record("Navigation.Stack.replace(_:)", expected: 3) {
                var stack = Self.held
                do { Benchmark.consume(try stack.replace(Self.next)) } catch {}
            }
        }

        @Test
        func `Navigation.Dialog.map(_:)`() {
            Self.record("Navigation.Dialog.map(_:)", expected: 1) {
                Benchmark.consume(Self.dialog?.map { $0 + 1 })
            }
        }

        @Test
        func `Navigation.Dialog.Button.init(_:role:answer:)`() {
            Self.record("Navigation.Dialog.Button.init(_:role:answer:)", expected: 0) {
                Benchmark.consume(Navigation.Dialog.Button(1, role: .cancel, answer: 1))
            }
        }

        @Test
        func `Navigation.Dialog.Button.map(_:)`() {
            Self.record("Navigation.Dialog.Button.map(_:)", expected: 0) {
                Benchmark.consume(Self.buttons[0].map { $0 + 1 })
            }
        }
    }
#endif
