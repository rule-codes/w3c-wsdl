import W3C_XML

extension W3C.WSDL {

    public struct Message: Sendable, Hashable {

        public var name: String

        public var parts: [Part]

        public init(name: String, parts: [Part]) {
            self.name = name
            self.parts = parts
        }
    }
}

extension W3C.WSDL.Message {

    init(_ element: W3C.XML.Element, in scope: W3C.XML.Namespace.Scope) throws(W3C.WSDL.Error) {
        let scope = scope.entering(element)
        var parts: [Part] = []
        for child in element.children where child.name.local == "part" { parts.append(try Part(child, in: scope.entering(child))) }
        self.init(name: try W3C.WSDL.name(of: element), parts: parts)
    }
}
