import W3C_XML
public import W3C_XML_Schema_2

extension W3C.WSDL.PortType {

    public struct Direction: Sendable, Hashable {

        public var name: String?

        public var message: W3C.XML.Schema.`2`.QName

        public init(name: String? = nil, message: W3C.XML.Schema.`2`.QName) {
            self.name = name
            self.message = message
        }
    }
}

extension W3C.WSDL.PortType.Direction {

    init(_ element: W3C.XML.Element, in scope: W3C.XML.Namespace.Scope) throws(W3C.WSDL.Error) {
        self.init(
            name: element.attribute("name"),
            message: try W3C.WSDL.reference(try W3C.WSDL.text("message", of: element), in: scope)
        )
    }
}
