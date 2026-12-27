import W3C_XML

extension W3C.WSDL.Binding {

    public enum Use: String, Sendable, Hashable {

        case literal

        case encoded
    }
}

extension W3C.WSDL.Binding.Use {

    init(of element: W3C.XML.Element) throws(W3C.WSDL.Error) {
        let text = element.attribute("use") ?? Self.literal.rawValue
        guard let use = Self(rawValue: text) else { throw .value(text, attribute: "use", of: element.name.local) }
        self = use
    }
}
