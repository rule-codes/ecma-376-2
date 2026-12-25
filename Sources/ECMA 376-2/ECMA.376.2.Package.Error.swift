public import ISO_21320_1
public import W3C_XML

extension ECMA.`376`.`2`.Package {
    public enum Error: Swift::Error, Hashable {
        case archive(ISO.`21320`.`1`.Archive.Directory.Error)
        case missing(ECMA.`376`.`2`.Part.Name)
        case markup(W3C.XML.Parse.Error)
        case target(String)
        case relationship(ECMA.`376`.`2`.Relationship.Kind)
        case unexpected(String)
    }
}
