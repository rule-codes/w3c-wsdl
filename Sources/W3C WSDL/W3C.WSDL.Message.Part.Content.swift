public import W3C_XML_Schema_2

extension W3C.WSDL.Message.Part {

    public enum Content: Sendable, Hashable {

        case element(W3C.XML.Schema.`2`.QName)

        case type(W3C.XML.Schema.`2`.QName)
    }
}
