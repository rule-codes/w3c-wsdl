import W3C_XML

extension W3C.WSDL {

    public struct PortType: Sendable, Hashable {

        public var name: String

        public var operations: [Operation]

        public init(name: String, operations: [Operation]) {
            self.name = name
            self.operations = operations
        }
    }
}

extension W3C.WSDL.PortType {

    init(_ element: W3C.XML.Element, in scope: W3C.XML.Namespace.Scope) throws(W3C.WSDL.Error) {
        let scope = scope.entering(element)
        var operations: [Operation] = []
        for child in element.children where child.name.local == "operation" {
            operations.append(try Operation(child, in: scope.entering(child)))
        }
        self.init(name: try W3C.WSDL.name(of: element), operations: operations)
    }
}
