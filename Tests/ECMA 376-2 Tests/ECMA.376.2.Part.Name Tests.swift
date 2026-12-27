import ECMA_376_2
import Testing

@Suite
struct `ECMA.376.2.Part.Name Tests` {

    @Test
    func `a part name is given its leading slash`() {
        let name = ECMA.`376`.`2`.Part.Name("word/document.xml")

        #expect(name.value == "/word/document.xml")
    }

    @Test
    func `a combining mark after a slash does not hide the slash`() {
        let bare = ECMA.`376`.`2`.Part.Name("\u{301}.xml")
        let nested = ECMA.`376`.`2`.Part.Name("/word/\u{301}.xml")

        #expect(Array(bare.value.utf8) == Array("/\u{301}.xml".utf8))
        #expect(ECMA.`376`.`2`.Part.Name(bare.value).value == bare.value)
        #expect(bare.relationships.value == "/_rels/\u{301}.xml.rels")
        #expect(nested.relationships.value == "/word/_rels/\u{301}.xml.rels")
    }

    @Test
    func `a target outside the package names no part`() {
        for target in ["https://example.com/styles.xml", "not a uri"] {
            #expect(throws: ECMA.`376`.`2`.Package.Error.target(target)) {
                try ECMA.`376`.`2`.Part.Name.root.resolve(target)
            }
        }
    }
}
