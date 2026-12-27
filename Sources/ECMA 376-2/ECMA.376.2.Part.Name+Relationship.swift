import IETF_RFC_3986

extension ECMA.`376`.`2`.Part.Name {
    public var relationships: ECMA.`376`.`2`.Part.Name {
        let last = value.utf8.reversed().prefix { $0 != UInt8(ascii: "/") }.count
        return ECMA.`376`.`2`.Part.Name(
            Substring(value.utf8.dropLast(last)) + "_rels/" + Substring(value.utf8.suffix(last)) + ".rels"
        )
    }

    public func resolve(_ target: String) throws(ECMA.`376`.`2`.Package.Error) -> ECMA.`376`.`2`.Part.Name {
        let package = "pack://package"
        let resolved: String
        do throws(IETF.RFC.`3986`.Error) {
            resolved = try IETF.RFC.`3986`.URI(package + value).resolve(target).value
        } catch {
            throw .target(target)
        }
        guard resolved.hasPrefix(package + "/") else { throw .target(target) }
        return ECMA.`376`.`2`.Part.Name(String(resolved.dropFirst(package.utf8.count)))
    }
}
