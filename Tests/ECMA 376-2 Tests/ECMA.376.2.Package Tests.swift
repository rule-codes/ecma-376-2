import Byte
import ECMA_376_2
import ISO_21320_1
import Testing
import W3C_XML

enum `ECMA.376.2.Package Tests` {}

extension `ECMA.376.2.Package Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `ECMA.376.2.Package Tests`.Test {
    static func package(_ parts: [(path: ISO.`21320`.`1`.Name, content: String)]) throws(ECMA.`376`.`2`.Package.Error) -> ECMA.`376`.`2`.Package {
        var archive = ISO.`21320`.`1`.Archive()
        for part in parts {
            do throws(ISO.`21320`.`1`.Archive.Error) {
                try archive.add(path: part.path, content: part.content)
            } catch {
                preconditionFailure("fixture entry \(part.path) is not archivable: \(error)")
            }
        }
        return try ECMA.`376`.`2`.Package(archive.finalize().map(Byte.init(bitPattern:)))
    }

    static let relationships = """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">\
        <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" \
        Target="word/document.xml"/>\
        <Relationship Id="rId2" Type="http://purl.oclc.org/ooxml/officeDocument/relationships/header" Target="header1.xml"/>\
        <Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/hyperlink" \
        Target="https://example.com/" TargetMode="External"/>\
        <Relationship Id="rId4" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" \
        Target="docProps/core.xml"/>\
        </Relationships>
        """
}

extension `ECMA.376.2.Package Tests`.Test.Unit {
    @Test func `a part is found by its name, compared without regard to case`() throws {
        let package = try `ECMA.376.2.Package Tests`.Test.package([("word/document.xml", "<w:document/>")])
        #expect(try package.part(ECMA.`376`.`2`.Part.Name("/Word/Document.XML")) == [Byte](utf8: "<w:document/>"))
        #expect(package.names == [ECMA.`376`.`2`.Part.Name("/word/document.xml")])
    }

    @Test func `a part's relationships are in the relationships part beside it, the package's in its root`() {
        #expect(ECMA.`376`.`2`.Part.Name("word/document.xml").relationships == ECMA.`376`.`2`.Part.Name("/word/_rels/document.xml.rels"))
        #expect(ECMA.`376`.`2`.Part.Name.root.relationships == ECMA.`376`.`2`.Part.Name("/_rels/.rels"))
    }

    @Test func `a relationship's target resolves against the name of its source`() throws {
        let document = ECMA.`376`.`2`.Part.Name("/word/document.xml")
        #expect(try ECMA.`376`.`2`.Part.Name.root.resolve("word/document.xml") == document)
        #expect(try document.resolve("header1.xml") == ECMA.`376`.`2`.Part.Name("/word/header1.xml"))
        #expect(try document.resolve("../customXml/item1.xml") == ECMA.`376`.`2`.Part.Name("/customXml/item1.xml"))
        #expect(try document.resolve("/xl/workbook.xml") == ECMA.`376`.`2`.Part.Name("/xl/workbook.xml"))
    }

    @Test func `relationships are read in order, with their kind in Transitional and Strict, and their mode`() throws {
        let package = try `ECMA.376.2.Package Tests`.Test.package([("_rels/.rels", `ECMA.376.2.Package Tests`.Test.relationships)])
        let relationships = try package.relationships(of: .root)
        #expect(relationships.map(\.id) == ["rId1", "rId2", "rId3", "rId4"])
        #expect(relationships.map(\.kind) == [.officeDocument, .header, ECMA.`376`.`2`.Relationship.Kind("hyperlink"), nil])
        #expect(relationships.map(\.mode) == [.internal, .internal, .external, .internal])
    }

    @Test func `a package's main part is the target of its office document relationship`() throws {
        let package = try `ECMA.376.2.Package Tests`.Test.package([("_rels/.rels", `ECMA.376.2.Package Tests`.Test.relationships)])
        #expect(try package.target(of: .officeDocument, from: .root) == ECMA.`376`.`2`.Part.Name("/word/document.xml"))
    }
}

extension `ECMA.376.2.Package Tests`.Test.`Edge Case` {
    @Test func `a part without a relationships part has no relationships`() throws {
        let package = try `ECMA.376.2.Package Tests`.Test.package([("word/document.xml", "<w:document/>")])
        #expect(try package.relationships(of: ECMA.`376`.`2`.Part.Name("/word/document.xml")).isEmpty)
    }

    @Test func `a missing part is reported by its name`() throws {
        let package = try `ECMA.376.2.Package Tests`.Test.package([("word/document.xml", "<w:document/>")])
        #expect(throws: ECMA.`376`.`2`.Package.Error.missing(ECMA.`376`.`2`.Part.Name("/word/styles.xml"))) {
            try package.part(ECMA.`376`.`2`.Part.Name("word/styles.xml"))
        }
    }

    @Test func `a package without the relationship a format requires reports the relationship's kind`() throws {
        let package = try `ECMA.376.2.Package Tests`.Test.package([("word/document.xml", "<w:document/>")])
        #expect(throws: ECMA.`376`.`2`.Package.Error.relationship(.officeDocument)) {
            try package.target(of: .officeDocument, from: .root)
        }
    }

    @Test func `bytes that are no ZIP archive are no package`() {
        #expect(throws: ECMA.`376`.`2`.Package.Error.self) {
            try ECMA.`376`.`2`.Package([Byte](utf8: "PK"))
        }
    }

    @Test func `a relationships part that is no well-formed XML is refused`() throws {
        let package = try `ECMA.376.2.Package Tests`.Test.package([("_rels/.rels", "<Relationships>")])
        #expect(throws: ECMA.`376`.`2`.Package.Error.self) {
            try package.relationships(of: .root)
        }
    }

    @Test func `a relationships part with another root element is refused by that element`() throws {
        let package = try `ECMA.376.2.Package Tests`.Test.package([("_rels/.rels", "<Types/>")])
        #expect(throws: ECMA.`376`.`2`.Package.Error.unexpected("Types")) {
            try package.relationships(of: .root)
        }
    }
}

extension `ECMA.376.2.Package Tests`.Test.`Edge Case` {
    @Test func `part names fold only ASCII letters when compared`() {
        #expect(ECMA.`376`.`2`.Part.Name("/word/Document.xml") == ECMA.`376`.`2`.Part.Name("/WORD/document.XML"))
        #expect(Set([ECMA.`376`.`2`.Part.Name("/word/Document.xml"), ECMA.`376`.`2`.Part.Name("/WORD/document.XML")]).count == 1)
        #expect(ECMA.`376`.`2`.Part.Name("/\u{C9}.xml") != ECMA.`376`.`2`.Part.Name("/\u{E9}.xml"))
        #expect(ECMA.`376`.`2`.Part.Name("/\u{212A}.xml") != ECMA.`376`.`2`.Part.Name("/k.xml"))
        #expect(Set([ECMA.`376`.`2`.Part.Name("/\u{C9}.xml"), ECMA.`376`.`2`.Part.Name("/\u{E9}.xml")]).count == 2)
    }
}

extension `ECMA.376.2.Package Tests`.Test.Unit {
    @Test func `a package contains the parts of its archive and no other`() throws {
        let package = try `ECMA.376.2.Package Tests`.Test.package([("word/document.xml", "<w:document/>")])
        #expect(package.contains(ECMA.`376`.`2`.Part.Name("/word/document.xml")))
        #expect(!package.contains(ECMA.`376`.`2`.Part.Name("/word/styles.xml")))
    }

    @Test func `a part is read as markup`() throws {
        let package = try `ECMA.376.2.Package Tests`.Test.package([("word/document.xml", "<document id=\"a\"/>")])
        let root = try package.markup(ECMA.`376`.`2`.Part.Name("/word/document.xml"))
        #expect(root.name.local == "document")
        #expect(root.attribute("id") == "a")
    }

    @Test(arguments: [
        (ECMA.`376`.`2`.Relationship.Kind.officeDocument, "officeDocument"),
        (.header, "header"),
        (.footer, "footer"),
        (.worksheet, "worksheet"),
        (.sharedStrings, "sharedStrings"),
    ])
    func `a kind is named by the end of its relationship type`(kind: ECMA.`376`.`2`.Relationship.Kind, name: String) {
        for base in ["http://schemas.openxmlformats.org/officeDocument/2006/relationships/", "http://purl.oclc.org/ooxml/officeDocument/relationships/"] {
            let relationship = ECMA.`376`.`2`.Relationship(id: "rId1", type: base + name, target: "a.xml")
            #expect(relationship.kind == kind)
            #expect(relationship.mode == .internal)
        }
    }

    @Test func `a part name is described by its value`() {
        #expect(String(describing: ECMA.`376`.`2`.Part.Name("word/document.xml")) == "/word/document.xml")
    }
}

extension `ECMA.376.2.Package Tests`.Test.`Edge Case` {
    @Test(arguments: [
        "<Relationship Type=\"t\" Target=\"a.xml\"/>",
        "<Relationship Id=\"rId1\" Target=\"a.xml\"/>",
        "<Relationship Id=\"rId1\" Type=\"t\"/>",
    ])
    func `a relationship without its id, type or target is refused`(element: String) throws {
        let package = try `ECMA.376.2.Package Tests`.Test.package([("_rels/.rels", "<Relationships>\(element)</Relationships>")])
        #expect(throws: ECMA.`376`.`2`.Package.Error.unexpected("Relationship")) {
            try package.relationships(of: .root)
        }
    }

    @Test func `an element that is no relationship is passed over`() throws {
        let package = try `ECMA.376.2.Package Tests`.Test.package([
            ("_rels/.rels", "<Relationships><Other/><Relationship Id=\"rId1\" Type=\"t\" Target=\"a.xml\"/></Relationships>")
        ])
        #expect(try package.relationships(of: .root) == [ECMA.`376`.`2`.Relationship(id: "rId1", type: "t", target: "a.xml")])
    }

    @Test func `an external relationship has no part as its target`() throws {
        let type = "http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument"
        let package = try `ECMA.376.2.Package Tests`.Test.package([
            ("_rels/.rels", "<Relationships><Relationship Id=\"rId1\" Type=\"\(type)\" Target=\"https://example.com/\" TargetMode=\"External\"/></Relationships>")
        ])
        #expect(throws: ECMA.`376`.`2`.Package.Error.relationship(.officeDocument)) {
            try package.target(of: .officeDocument, from: .root)
        }
    }
}

extension `ECMA.376.2.Package Tests`.Test.`Edge Case` {
    @Test func `a part whose bytes are damaged is refused as an error of the archive`() throws {
        let path = "word/document.xml"
        var archive = ISO.`21320`.`1`.Archive()
        try archive.add(path: "word/document.xml", content: "<w:document/>")
        var bytes = archive.finalize().map(Byte.init(bitPattern:))
        let first = 30 + path.utf8.count
        bytes[first] = Byte(bytes[first].underlying ^ 0xFF)
        let package = try ECMA.`376`.`2`.Package(bytes)

        let error = #expect(throws: ECMA.`376`.`2`.Package.Error.self) {
            try package.part(ECMA.`376`.`2`.Part.Name(path))
        }
        guard case .archive = error else {
            Issue.record("the damaged part is reported as \(String(describing: error))")
            return
        }
    }
}

extension `ECMA.376.2.Package Tests`.Test.`Edge Case` {
    static func nested(_ levels: Int) throws(ECMA.`376`.`2`.Package.Error) -> ECMA.`376`.`2`.Package {
        let content = String(repeating: "<a>", count: levels) + String(repeating: "</a>", count: levels)
        return try `ECMA.376.2.Package Tests`.Test.package([("word/document.xml", content)])
    }

    @Test func `markup of 256 levels is read`() throws {
        let root = try Self.nested(256).markup(ECMA.`376`.`2`.Part.Name("/word/document.xml"))
        #expect(root.name.local == "a")
    }

    @Test(arguments: [257, 9_900])
    func `markup nested past 256 levels is refused`(levels: Int) throws {
        let package = try Self.nested(levels)
        let refusal = #expect(throws: ECMA.`376`.`2`.Package.Error.self) {
            _ = try package.markup(ECMA.`376`.`2`.Part.Name("/word/document.xml"))
        }
        guard case .markup(let error) = refusal else {
            Issue.record("refused as \(String(describing: refusal))")
            return
        }
        #expect(error.reason == .depthExceeded(limit: 256))
    }
}
