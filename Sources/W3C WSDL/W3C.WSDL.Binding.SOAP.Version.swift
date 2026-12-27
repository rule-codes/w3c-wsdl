import W3C_XML

extension W3C.WSDL.Binding.SOAP {

    public enum Version: String, Sendable, Hashable {

        case v1_1 = "http://schemas.xmlsoap.org/wsdl/soap/"

        case v1_2 = "http://schemas.xmlsoap.org/wsdl/soap12/"
    }
}

extension W3C.WSDL.Binding.SOAP.Version {

    init?(of element: W3C.XML.Element, in scope: W3C.XML.Namespace.Scope) {
        guard let namespace = scope.entering(element).namespace(prefix: element.name.prefix) else { return nil }
        self.init(rawValue: namespace.value)
    }
}
