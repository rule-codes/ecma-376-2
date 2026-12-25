import ECMA_376_2
import Testing

@Suite
struct `ECMA.376.2.Part.Name Tests` {

    @Test
    func `a part name is given its leading slash`() {
        let name = ECMA.`376`.`2`.Part.Name("word/document.xml")

        #expect(name.value == "/word/document.xml")
    }
}
