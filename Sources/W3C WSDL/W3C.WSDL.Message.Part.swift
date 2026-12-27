import W3C_XML

extension W3C.WSDL.Message {

    public struct Part: Sendable, Hashable {

        public var name: String

        public var content: Content

        public init(name: String, content: Content) {
            self.name = name
            self.content = content
        }
    }
}

extension W3C.WSDL.Message.Part {

    init(_ element: W3C.XML.Element, in scope: W3C.XML.Namespace.Scope) throws(W3C.WSDL.Error) {
        let name = try W3C.WSDL.name(of: element)
        if let text = element.attribute("element") {
            self.init(name: name, content: .element(try W3C.WSDL.reference(text, in: scope)))
        } else {
            self.init(name: name, content: .type(try W3C.WSDL.reference(try W3C.WSDL.text("type", of: element), in: scope)))
        }
    }
}
