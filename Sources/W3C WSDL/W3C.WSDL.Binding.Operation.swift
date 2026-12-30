import Product_Macro
import W3C_XML

extension W3C.WSDL.Binding {

    @Memberwise
    public struct Operation: Sendable, Hashable {

        public var name: String

        public var action: String?

        public var style: SOAP.Style?

        public var input: Direction = Direction()

        public var output: Direction = Direction()
    }
}

extension W3C.WSDL.Binding.Operation {

    init(_ element: W3C.XML.Element, in scope: W3C.XML.Namespace.Scope) throws(W3C.WSDL.Error) {
        self.init(name: try W3C.WSDL.name(of: element))
        for child in element.children {
            if child.name.local == "operation", W3C.WSDL.Binding.SOAP.Version(of: child, in: scope) != nil {
                action = child.attribute("soapAction")
                style = try W3C.WSDL.Binding.SOAP.Style(of: child)
            } else if W3C.WSDL.isOwn(child, in: scope) {
                let inner = scope.entering(child)
                if child.name.local == "input" { input = try W3C.WSDL.Binding.Direction(child, in: inner) }
                if child.name.local == "output" { output = try W3C.WSDL.Binding.Direction(child, in: inner) }
            }
        }
    }
}
