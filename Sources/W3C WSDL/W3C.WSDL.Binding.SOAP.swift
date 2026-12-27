import W3C_XML

extension W3C.WSDL.Binding {

    public struct SOAP: Sendable, Hashable {

        public var version: Version

        public var style: Style

        public var transport: String

        public init(version: Version, style: Style = .document, transport: String) {
            self.version = version
            self.style = style
            self.transport = transport
        }
    }
}

extension W3C.WSDL.Binding.SOAP {

    init?(_ element: W3C.XML.Element, in scope: W3C.XML.Namespace.Scope) throws(W3C.WSDL.Error) {
        guard element.name.local == "binding", let version = Version(of: element, in: scope) else { return nil }
        self.init(
            version: version,
            style: try Style(of: element) ?? .document,
            transport: element.attribute("transport") ?? ""
        )
    }
}
