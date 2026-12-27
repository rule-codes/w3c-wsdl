public import IETF_RFC_3987
import W3C_XML

extension W3C.WSDL {

    public struct Import: Sendable, Hashable {

        public var namespace: IETF.RFC.`3987`.IRI.Reference?

        public var location: String

        public init(namespace: IETF.RFC.`3987`.IRI.Reference?, location: String) {
            self.namespace = namespace
            self.location = location
        }
    }
}

extension W3C.WSDL.Import {

    init(_ element: W3C.XML.Element) throws(W3C.WSDL.Error) {
        self.init(
            namespace: try W3C.WSDL.namespace(element.attribute("namespace"), of: "import"),
            location: try W3C.WSDL.text("location", of: element)
        )
    }
}
