public import IETF_RFC_3987
import W3C_XML

extension W3C.WSDL.Binding {

    public struct Direction: Sendable, Hashable {

        public var use: Use

        public var namespace: IETF.RFC.`3987`.IRI.Reference?

        public var parts: [String]?

        public var headers: [Header]

        public init(
            use: Use = .literal,
            namespace: IETF.RFC.`3987`.IRI.Reference? = nil,
            parts: [String]? = nil,
            headers: [Header] = []
        ) {
            self.use = use
            self.namespace = namespace
            self.parts = parts
            self.headers = headers
        }
    }
}

extension W3C.WSDL.Binding.Direction {

    init(_ element: W3C.XML.Element, in scope: W3C.XML.Namespace.Scope) throws(W3C.WSDL.Error) {
        self.init()
        let children = element.children.flatMap { $0.name.local == "multipartRelated" ? $0.children.flatMap(\.children) : [$0] }
        for child in children where W3C.WSDL.Binding.SOAP.Version(of: child, in: scope) != nil {
            switch child.name.local {
            case "body":
                use = try W3C.WSDL.Binding.Use(of: child)
                namespace = try W3C.WSDL.namespace(child.attribute("namespace"), of: "body")
                parts = child.attribute("parts").map { $0.split(whereSeparator: \.isWhitespace).map(String.init) }

            case "header": headers.append(try W3C.WSDL.Binding.Header(child, in: scope.entering(child)))
            default: continue
            }
        }
    }
}
