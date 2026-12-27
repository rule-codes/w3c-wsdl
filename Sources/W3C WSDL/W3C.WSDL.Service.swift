import W3C_XML

extension W3C.WSDL {

    public struct Service: Sendable, Hashable {

        public var name: String

        public var ports: [Port]

        public init(name: String, ports: [Port]) {
            self.name = name
            self.ports = ports
        }
    }
}

extension W3C.WSDL.Service {

    init(_ element: W3C.XML.Element, in scope: W3C.XML.Namespace.Scope) throws(W3C.WSDL.Error) {
        let scope = scope.entering(element)
        var ports: [Port] = []
        for child in element.children where child.name.local == "port" { ports.append(try Port(child, in: scope.entering(child))) }
        self.init(name: try W3C.WSDL.name(of: element), ports: ports)
    }
}
