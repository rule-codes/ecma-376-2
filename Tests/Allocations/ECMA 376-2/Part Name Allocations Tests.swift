#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import ECMA_376_2
    import Testing

    extension Allocations {
        static let document = ECMA.`376`.`2`.Part.Name("/word/document.xml")

        @Test
        func `a resolved target parses and resolves the part name as a URI`() {
            Self.record("ECMA.`376`.`2`.Part.Name.resolve(_:)", expected: 9) {
                do throws(ECMA.`376`.`2`.Package.Error) {
                    Benchmark.consume(try Self.document.resolve("styles.xml"))
                } catch {}
            }
        }
    }
#endif
