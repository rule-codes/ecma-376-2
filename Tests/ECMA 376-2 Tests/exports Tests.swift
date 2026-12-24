import ECMA_376_2
import Testing

@Suite
struct `exports Tests` {

    @Test
    func `a type of part 2 is read at its path through this module`() {
        let name = ECMA.`376`.`2`.Part.Name("word/document.xml")

        #expect(name.value == "/word/document.xml")
    }
}
