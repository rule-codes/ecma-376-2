public import W3C_XML

extension ECMA.`376`.`2`.Package {
    public func markup(_ name: ECMA.`376`.`2`.Part.Name) throws(ECMA.`376`.`2`.Package.Error) -> W3C.XML.Element {
        let bytes = try part(name)
        do throws(W3C.XML.Parse.Error) {
            return try W3C.XML.Document(bytes.map({ $0.underlying })).root
        } catch {
            throw .markup(error)
        }
    }
}
