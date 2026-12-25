import IETF_RFC_3986

extension ECMA.`376`.`2`.Part.Name {
    public var relationships: ECMA.`376`.`2`.Part.Name {
        guard let slash = value.lastIndex(of: "/") else { preconditionFailure() }
        return ECMA.`376`.`2`.Part.Name(value[...slash] + "_rels/" + value[value.index(after: slash)...] + ".rels")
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
