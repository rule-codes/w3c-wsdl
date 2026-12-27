import W3C_XML
public import W3C_XML_Schema_2

extension W3C.WSDL {

    public struct Binding: Sendable, Hashable {

        public var name: String

        public var portType: W3C.XML.Schema.`2`.QName

        public var soap: SOAP?

        public var operations: [Operation]

        public init(name: String, portType: W3C.XML.Schema.`2`.QName, soap: SOAP? = nil, operations: [Operation] = []) {
            self.name = name
            self.portType = portType
            self.soap = soap
            self.operations = operations
        }
    }
}

extension W3C.WSDL.Binding {

    init(_ element: W3C.XML.Element, in scope: W3C.XML.Namespace.Scope) throws(W3C.WSDL.Error) {
        let scope = scope.entering(element)
        self.init(
            name: try W3C.WSDL.name(of: element),
            portType: try W3C.WSDL.reference(try W3C.WSDL.text("type", of: element), in: scope)
        )
        for child in element.children {
            if let stated = try SOAP(child, in: scope) { soap = stated }
            guard child.name.local == "operation", W3C.WSDL.isOwn(child, in: scope) else { continue }
            operations.append(try Operation(child, in: scope.entering(child)))
        }
    }
}
