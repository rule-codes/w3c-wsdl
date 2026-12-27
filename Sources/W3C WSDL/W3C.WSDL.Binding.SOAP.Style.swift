import W3C_XML

extension W3C.WSDL.Binding.SOAP {

    public enum Style: String, Sendable, Hashable {

        case document

        case rpc
    }
}

extension W3C.WSDL.Binding.SOAP.Style {

    init?(of element: W3C.XML.Element) throws(W3C.WSDL.Error) {
        guard let text = element.attribute("style") else { return nil }
        guard let style = Self(rawValue: text) else { throw .value(text, attribute: "style", of: element.name.local) }
        self = style
    }
}
