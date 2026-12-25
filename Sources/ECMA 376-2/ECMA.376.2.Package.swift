public import Byte
public import ISO_21320_1

extension ECMA.`376`.`2` {
    public struct Package: Sendable {
        let directory: ISO.`21320`.`1`.Archive.Directory
    }
}

extension ECMA.`376`.`2`.Package {
    public init(_ bytes: [Byte]) throws(ECMA.`376`.`2`.Package.Error) {
        do throws(ISO.`21320`.`1`.Archive.Directory.Error) {
            directory = try ISO.`21320`.`1`.Archive.Directory(bytes)
        } catch {
            throw .archive(error)
        }
    }

    public var names: [ECMA.`376`.`2`.Part.Name] {
        directory.entries.map { ECMA.`376`.`2`.Part.Name(String(describing: $0.path)) }
    }

    public func contains(_ name: ECMA.`376`.`2`.Part.Name) -> Bool {
        entry(name) != nil
    }

    public func part(_ name: ECMA.`376`.`2`.Part.Name) throws(ECMA.`376`.`2`.Package.Error) -> [Byte] {
        guard let entry = entry(name) else { throw .missing(name) }
        do throws(ISO.`21320`.`1`.Archive.Directory.Error) {
            return try directory.read(entry)
        } catch {
            throw .archive(error)
        }
    }

    func entry(_ name: ECMA.`376`.`2`.Part.Name) -> ISO.`21320`.`1`.Archive.Directory.Entry? {
        directory.entries.first { ECMA.`376`.`2`.Part.Name(String(describing: $0.path)) == name }
    }
}

extension ECMA.`376`.`2`.Package: Swift.Equatable {}
extension ECMA.`376`.`2`.Package: Swift.Hashable {}
