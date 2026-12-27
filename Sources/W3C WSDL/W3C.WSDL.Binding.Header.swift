import W3C_XML
public import W3C_XML_Schema_2

extension W3C.WSDL.Binding {

    public struct Header: Sendable, Hashable {

        public var message: W3C.XML.Schema.`2`.QName

        public var part: String

        public var use: Use

        public init(message: W3C.XML.Schema.`2`.QName, part: String, use: Use = .literal) {
            self.message = message
            self.part = part
            self.use = use
        }
    }
}

extension W3C.WSDL.Binding.Header {

    init(_ element: W3C.XML.Element, in scope: W3C.XML.Namespace.Scope) throws(W3C.WSDL.Error) {
        self.init(
            message: try W3C.WSDL.reference(try W3C.WSDL.text("message", of: element), in: scope),
            part: try W3C.WSDL.text("part", of: element),
            use: try W3C.WSDL.Binding.Use(of: element)
        )
    }
}
