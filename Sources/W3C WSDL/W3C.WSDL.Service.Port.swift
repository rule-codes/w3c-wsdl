import W3C_XML
public import W3C_XML_Schema_2

extension W3C.WSDL.Service {

    public struct Port: Sendable, Hashable {

        public var name: String

        public var binding: W3C.XML.Schema.`2`.QName

        public var address: String?

        public init(name: String, binding: W3C.XML.Schema.`2`.QName, address: String? = nil) {
            self.name = name
            self.binding = binding
            self.address = address
        }
    }
}

extension W3C.WSDL.Service.Port {

    init(_ element: W3C.XML.Element, in scope: W3C.XML.Namespace.Scope) throws(W3C.WSDL.Error) {
        self.init(
            name: try W3C.WSDL.name(of: element),
            binding: try W3C.WSDL.reference(try W3C.WSDL.text("binding", of: element), in: scope),
            address: element.children.first { $0.name.local == "address" }?.attribute("location")
        )
    }
}
