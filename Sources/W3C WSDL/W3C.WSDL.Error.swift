public import W3C_XML
public import W3C_XML_Schema_2

extension W3C.WSDL {

    public enum Error: Swift.Error, Hashable {

        case syntax(W3C.XML.Parse.Error)

        case schema(W3C.XML.Schema.`2`.Error)

        case root(String)

        case missing(attribute: String, of: String)

        case value(String, attribute: String, of: String)
    }
}
